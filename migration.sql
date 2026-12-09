-- CREATE ANNOUNCEMENTS TABLE (IF NOT EXISTS)
CREATE TABLE IF NOT EXISTS public.announcements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id TEXT NOT NULL,
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    broadcast_target TEXT NOT NULL,
    author_name TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Enable read access for all authenticated users on announcements"
    ON public.announcements FOR SELECT TO authenticated USING (true);

CREATE POLICY "Enable insert access for authenticated users on announcements"
    ON public.announcements FOR INSERT TO authenticated WITH CHECK (true);

-- CREATE NOTIFICATIONS TABLE
DROP TABLE IF EXISTS public.notifications CASCADE;

CREATE TABLE public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('assignment', 'notes', 'announcement', 'reminder', 'system')),
    sender_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    sender_name TEXT,
    broadcast_target TEXT,
    related_item_id UUID,
    related_item_type TEXT,
    is_read BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Enable RLS
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- Recreate RLS Policies
CREATE POLICY "Enable insert access for authenticated users on notifications"
    ON public.notifications FOR INSERT TO authenticated WITH CHECK (true);

CREATE POLICY "Users can delete their own notifications"
    ON public.notifications FOR DELETE TO authenticated USING (auth.uid() = user_id);

CREATE POLICY "Users can update their own notifications"
    ON public.notifications FOR UPDATE TO authenticated USING (auth.uid() = user_id);

CREATE POLICY "Users can view their own notifications"
    ON public.notifications FOR SELECT TO authenticated USING (auth.uid() = user_id);

-- Performance Indexes
CREATE INDEX IF NOT EXISTS notifications_user_id_idx ON public.notifications(user_id);
CREATE INDEX IF NOT EXISTS notifications_created_at_idx ON public.notifications(created_at DESC);
CREATE INDEX IF NOT EXISTS notifications_is_read_idx ON public.notifications(is_read);

-- Target matching helper function
CREATE OR REPLACE FUNCTION public.is_target_matched(user_dept TEXT, user_sem INT, target TEXT)
RETURNS BOOLEAN AS $$
DECLARE
    cleaned_target TEXT;
    year_part TEXT;
    target_year INT;
    user_year INT;
BEGIN
    IF target IS NULL OR trim(target) = '' OR target ILIKE '%All%' THEN
        RETURN TRUE;
    END IF;

    cleaned_target := trim(target);
    
    IF user_dept IS NULL OR NOT (cleaned_target ILIKE '%' || user_dept || '%') THEN
        RETURN FALSE;
    END IF;

    IF cleaned_target ILIKE '%Year%' THEN
        year_part := substring(cleaned_target from '(?i)Year\s+(\d+)');
        IF year_part IS NOT NULL THEN
            target_year := year_part::INT;
            user_year := (user_sem + 1) / 2;
            RETURN user_year = target_year;
        END IF;
    END IF;

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger function for Assignments
CREATE OR REPLACE FUNCTION public.on_assignment_created()
RETURNS TRIGGER AS $$
DECLARE
    author_row RECORD;
    target_user RECORD;
    sender_uuid UUID;
BEGIN
    BEGIN
        sender_uuid := NEW.user_id::UUID;
    EXCEPTION WHEN OTHERS THEN
        sender_uuid := NULL;
    END;

    SELECT name INTO author_row FROM public.users WHERE id = sender_uuid;

    FOR target_user IN 
        SELECT id, department, semester FROM public.users 
        WHERE id <> sender_uuid AND public.is_target_matched(department, semester, NEW.broadcast_target)
    LOOP
        INSERT INTO public.notifications (
            user_id,
            title,
            message,
            type,
            sender_id,
            sender_name,
            broadcast_target,
            related_item_id,
            related_item_type,
            is_read
        ) VALUES (
            target_user.id,
            '📋 New Assignment: ' || NEW.title,
            NEW.subject || ' - Due ' || to_char(to_timestamp(NEW.due_date / 1000), 'Mon DD'),
            'assignment',
            sender_uuid,
            COALESCE(author_row.name, NEW.posted_by, 'Student'),
            NEW.broadcast_target,
            NEW.id,
            'assignment',
            false
        );
    END LOOP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER tr_assignment_created
    AFTER INSERT ON public.assignments
    FOR EACH ROW
    EXECUTE FUNCTION public.on_assignment_created();

-- Trigger function for Resources (Notes)
CREATE OR REPLACE FUNCTION public.on_resource_created()
RETURNS TRIGGER AS $$
DECLARE
    author_row RECORD;
    target_user RECORD;
    sender_uuid UUID;
BEGIN
    BEGIN
        sender_uuid := NEW.user_id::UUID;
    EXCEPTION WHEN OTHERS THEN
        sender_uuid := NULL;
    END;

    SELECT name INTO author_row FROM public.users WHERE id = sender_uuid;

    FOR target_user IN 
        SELECT id, department, semester FROM public.users 
        WHERE id <> sender_uuid AND public.is_target_matched(department, semester, NEW.broadcast_target)
    LOOP
        INSERT INTO public.notifications (
            user_id,
            title,
            message,
            type,
            sender_id,
            sender_name,
            broadcast_target,
            related_item_id,
            related_item_type,
            is_read
        ) VALUES (
            target_user.id,
            '📚 Notes Uploaded: ' || NEW.title,
            NEW.subject || ' - ' || NEW.resource_type,
            'notes',
            sender_uuid,
            COALESCE(author_row.name, 'Student'),
            NEW.broadcast_target,
            NEW.id,
            'notes',
            false
        );
    END LOOP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER tr_resource_created
    AFTER INSERT ON public.resources
    FOR EACH ROW
    EXECUTE FUNCTION public.on_resource_created();

-- Trigger function for Announcements
CREATE OR REPLACE FUNCTION public.on_announcement_created()
RETURNS TRIGGER AS $$
DECLARE
    author_row RECORD;
    target_user RECORD;
    sender_uuid UUID;
BEGIN
    BEGIN
        sender_uuid := NEW.user_id::UUID;
    EXCEPTION WHEN OTHERS THEN
        sender_uuid := NULL;
    END;

    SELECT name INTO author_row FROM public.users WHERE id = sender_uuid;

    FOR target_user IN 
        SELECT id, department, semester FROM public.users 
        WHERE id <> sender_uuid AND public.is_target_matched(department, semester, NEW.broadcast_target)
    LOOP
        INSERT INTO public.notifications (
            user_id,
            title,
            message,
            type,
            sender_id,
            sender_name,
            broadcast_target,
            related_item_id,
            related_item_type,
            is_read
        ) VALUES (
            target_user.id,
            '📢 ' || NEW.title,
            substring(NEW.content from 1 for 120),
            'announcement',
            sender_uuid,
            COALESCE(author_row.name, NEW.author_name, 'Instructor'),
            NEW.broadcast_target,
            NEW.id,
            'announcement',
            false
        );
    END LOOP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER tr_announcement_created
    AFTER INSERT ON public.announcements
    FOR EACH ROW
    EXECUTE FUNCTION public.on_announcement_created();

-- Enable publication realtime for new table
ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
