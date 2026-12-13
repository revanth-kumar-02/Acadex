-- 0002_rls_and_triggers.sql
-- Row Level Security policies, allowlist signup enforcement, and notification triggers

-- Helper: check if current user is an approved member of target class
CREATE OR REPLACE FUNCTION public.is_approved_class_member(target_class_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.class_memberships m
        WHERE m.class_id = target_class_id
          AND m.user_id = auth.uid()
          AND m.status = 'approved'
    );
$$;

-- Helper: check if current user is an approved admin of target class
CREATE OR REPLACE FUNCTION public.is_class_admin(target_class_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.class_memberships m
        WHERE m.class_id = target_class_id
          AND m.user_id = auth.uid()
          AND m.status = 'approved'
          AND m.role = 'admin'
    );
$$;

-- Allowlist check before creating auth.users row
CREATE OR REPLACE FUNCTION public.validate_allowlist_on_signup()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_roll TEXT;
    v_allowed RECORD;
BEGIN
    v_roll := trim(COALESCE(NEW.raw_user_meta_data ->> 'roll_number', ''));

    SELECT * INTO v_allowed
    FROM public.class_allowlist
    WHERE lower(email) = lower(NEW.email)
      AND lower(roll_number) = lower(v_roll)
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'not_in_allowlist: Email or roll number is not approved for this class.';
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_validate_allowlist_on_signup ON auth.users;
CREATE TRIGGER trg_validate_allowlist_on_signup
    BEFORE INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.validate_allowlist_on_signup();

-- Create profile and approved membership after auth.users insert
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_allowed RECORD;
    v_full_name TEXT;
BEGIN
    SELECT * INTO v_allowed
    FROM public.class_allowlist
    WHERE lower(email) = lower(NEW.email)
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'not_in_allowlist: Missing allowlist entry.';
    END IF;

    v_full_name := trim(COALESCE(NEW.raw_user_meta_data ->> 'full_name', split_part(NEW.email, '@', 1)));

    INSERT INTO public.profiles (id, class_id, full_name, email, roll_number)
    VALUES (NEW.id, v_allowed.class_id, v_full_name, NEW.email, v_allowed.roll_number);

    INSERT INTO public.class_memberships (class_id, user_id, role, status)
    VALUES (v_allowed.class_id, NEW.id, v_allowed.role, 'approved');

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_handle_new_user ON auth.users;
CREATE TRIGGER trg_handle_new_user
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Enable RLS on all tables
ALTER TABLE public.classes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.class_subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.class_allowlist ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.class_memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notification_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_notifications ENABLE ROW LEVEL SECURITY;

-- classes policies
CREATE POLICY "Approved members can view their class"
    ON public.classes FOR SELECT TO authenticated
    USING (public.is_approved_class_member(id));

-- class_subjects policies
CREATE POLICY "Approved members can view class subjects"
    ON public.class_subjects FOR SELECT TO authenticated
    USING (public.is_approved_class_member(class_id));

CREATE POLICY "Class admins can manage subjects"
    ON public.class_subjects FOR ALL TO authenticated
    USING (public.is_class_admin(class_id))
    WITH CHECK (public.is_class_admin(class_id));

-- class_allowlist policies (admin only)
CREATE POLICY "Class admins can manage allowlist"
    ON public.class_allowlist FOR ALL TO authenticated
    USING (public.is_class_admin(class_id))
    WITH CHECK (public.is_class_admin(class_id));

-- profiles policies
CREATE POLICY "Approved members can view classmate profiles"
    ON public.profiles FOR SELECT TO authenticated
    USING (public.is_approved_class_member(class_id));

CREATE POLICY "Users can update own profile without changing class_id"
    ON public.profiles FOR UPDATE TO authenticated
    USING (auth.uid() = id)
    WITH CHECK (
        auth.uid() = id
        AND class_id = (SELECT p.class_id FROM public.profiles p WHERE p.id = auth.uid())
    );

-- class_memberships policies
CREATE POLICY "Users can view own membership"
    ON public.class_memberships FOR SELECT TO authenticated
    USING (auth.uid() = user_id);

-- assignments policies
CREATE POLICY "Approved members can read class assignments"
    ON public.assignments FOR SELECT TO authenticated
    USING (public.is_approved_class_member(class_id));

CREATE POLICY "Approved members can create assignments as themselves"
    ON public.assignments FOR INSERT TO authenticated
    WITH CHECK (
        public.is_approved_class_member(class_id)
        AND created_by = auth.uid()
    );

CREATE POLICY "Creators can update own assignments"
    ON public.assignments FOR UPDATE TO authenticated
    USING (created_by = auth.uid() AND public.is_approved_class_member(class_id))
    WITH CHECK (created_by = auth.uid() AND public.is_approved_class_member(class_id));

CREATE POLICY "Creators can delete own assignments"
    ON public.assignments FOR DELETE TO authenticated
    USING (created_by = auth.uid() AND public.is_approved_class_member(class_id));

-- notes policies
CREATE POLICY "Approved members can read class notes"
    ON public.notes FOR SELECT TO authenticated
    USING (public.is_approved_class_member(class_id));

CREATE POLICY "Approved members can upload notes as themselves"
    ON public.notes FOR INSERT TO authenticated
    WITH CHECK (
        public.is_approved_class_member(class_id)
        AND uploaded_by = auth.uid()
    );

CREATE POLICY "Uploaders can update own notes"
    ON public.notes FOR UPDATE TO authenticated
    USING (uploaded_by = auth.uid() AND public.is_approved_class_member(class_id))
    WITH CHECK (uploaded_by = auth.uid() AND public.is_approved_class_member(class_id));

CREATE POLICY "Uploaders can delete own notes"
    ON public.notes FOR DELETE TO authenticated
    USING (uploaded_by = auth.uid() AND public.is_approved_class_member(class_id));

-- announcements policies
CREATE POLICY "Approved members can read class announcements"
    ON public.announcements FOR SELECT TO authenticated
    USING (public.is_approved_class_member(class_id));

CREATE POLICY "Approved members can create announcements as themselves"
    ON public.announcements FOR INSERT TO authenticated
    WITH CHECK (
        public.is_approved_class_member(class_id)
        AND created_by = auth.uid()
    );

CREATE POLICY "Creators can update own announcements"
    ON public.announcements FOR UPDATE TO authenticated
    USING (created_by = auth.uid() AND public.is_approved_class_member(class_id))
    WITH CHECK (created_by = auth.uid() AND public.is_approved_class_member(class_id));

CREATE POLICY "Creators can delete own announcements"
    ON public.announcements FOR DELETE TO authenticated
    USING (created_by = auth.uid() AND public.is_approved_class_member(class_id));

-- notification_events policies (read-only for approved class members; writes via trigger only)
CREATE POLICY "Approved members can read class notification events"
    ON public.notification_events FOR SELECT TO authenticated
    USING (public.is_approved_class_member(class_id));

-- user_notifications policies (strictly per-user)
CREATE POLICY "Users can read own notification states"
    ON public.user_notifications FOR SELECT TO authenticated
    USING (auth.uid() = user_id);

CREATE POLICY "Users can update own notification read state"
    ON public.user_notifications FOR UPDATE TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- Shared fan-out helper for notification triggers
CREATE OR REPLACE FUNCTION public.fanout_class_notification(
    p_class_id UUID,
    p_event_type TEXT,
    p_title TEXT,
    p_message TEXT,
    p_reference_type TEXT,
    p_reference_id UUID,
    p_created_by UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_event_id UUID;
BEGIN
    INSERT INTO public.notification_events (
        class_id, event_type, title, message, reference_type, reference_id, created_by
    )
    VALUES (
        p_class_id, p_event_type, p_title, p_message, p_reference_type, p_reference_id, p_created_by
    )
    ON CONFLICT (reference_type, reference_id) DO NOTHING
    RETURNING id INTO v_event_id;

    IF v_event_id IS NULL THEN
        RETURN;
    END IF;

    INSERT INTO public.user_notifications (notification_id, user_id)
    SELECT v_event_id, m.user_id
    FROM public.class_memberships m
    WHERE m.class_id = p_class_id
      AND m.status = 'approved'
      AND m.user_id <> p_created_by
    ON CONFLICT (notification_id, user_id) DO NOTHING;
END;
$$;

CREATE OR REPLACE FUNCTION public.on_assignment_created()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    PERFORM public.fanout_class_notification(
        NEW.class_id,
        'assignment',
        'New assignment posted',
        NEW.title || ' (' || NEW.subject || ')',
        'assignment',
        NEW.id,
        NEW.created_by
    );
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_assignment_created
    AFTER INSERT ON public.assignments
    FOR EACH ROW EXECUTE FUNCTION public.on_assignment_created();

CREATE OR REPLACE FUNCTION public.on_note_created()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    PERFORM public.fanout_class_notification(
        NEW.class_id,
        'note',
        'New study material uploaded',
        NEW.title || ' (' || NEW.subject || ')',
        'note',
        NEW.id,
        NEW.uploaded_by
    );
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_note_created
    AFTER INSERT ON public.notes
    FOR EACH ROW EXECUTE FUNCTION public.on_note_created();

CREATE OR REPLACE FUNCTION public.on_announcement_created()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    PERFORM public.fanout_class_notification(
        NEW.class_id,
        'announcement',
        'Class announcement',
        NEW.title,
        'announcement',
        NEW.id,
        NEW.created_by
    );
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_announcement_created
    AFTER INSERT ON public.announcements
    FOR EACH ROW EXECUTE FUNCTION public.on_announcement_created();

-- Enable Supabase Realtime
ALTER PUBLICATION supabase_realtime ADD TABLE public.assignments;
ALTER PUBLICATION supabase_realtime ADD TABLE public.notes;
ALTER PUBLICATION supabase_realtime ADD TABLE public.announcements;
ALTER PUBLICATION supabase_realtime ADD TABLE public.user_notifications;
