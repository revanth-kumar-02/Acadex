-- 0003_storage_buckets.sql
-- Private Supabase Storage buckets and RLS policies for Class

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
    (
        'class-notes',
        'class-notes',
        false,
        10485760,
        ARRAY[
            'application/pdf',
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
            'application/vnd.openxmlformats-officedocument.presentationml.presentation'
        ]
    ),
    (
        'assignment-attachments',
        'assignment-attachments',
        false,
        10485760,
        ARRAY[
            'application/pdf',
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
        ]
    )
ON CONFLICT (id) DO NOTHING;

-- Storage object policies: path prefix is `<class_id>/<user_id>/<filename>`
CREATE POLICY "Approved class members can read class files"
    ON storage.objects FOR SELECT TO authenticated
    USING (
        bucket_id IN ('class-notes', 'assignment-attachments')
        AND public.is_approved_class_member(((storage.foldername(name))[1])::uuid)
    );

CREATE POLICY "Approved class members can upload own files"
    ON storage.objects FOR INSERT TO authenticated
    WITH CHECK (
        bucket_id IN ('class-notes', 'assignment-attachments')
        AND public.is_approved_class_member(((storage.foldername(name))[1])::uuid)
        AND (storage.foldername(name))[2] = auth.uid()::text
    );

CREATE POLICY "Owners can delete own class files"
    ON storage.objects FOR DELETE TO authenticated
    USING (
        bucket_id IN ('class-notes', 'assignment-attachments')
        AND (storage.foldername(name))[2] = auth.uid()::text
    );
