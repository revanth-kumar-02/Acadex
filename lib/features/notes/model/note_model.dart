/// Domain model for a shared study note.
class NoteModel {
  const NoteModel({
    required this.id,
    required this.classId,
    required this.title,
    required this.subject,
    required this.fileUrl,
    required this.fileName,
    required this.fileType,
    required this.fileSizeBytes,
    required this.uploadedBy,
    required this.createdAt,
    this.uploaderName = 'Classmate',
    this.description,
  });

  final String id;
  final String classId;
  final String title;
  final String subject;
  final String fileUrl;
  final String fileName;
  final String fileType;
  final int fileSizeBytes;
  final String uploadedBy;
  final DateTime createdAt;
  final String uploaderName;
  final String? description;

  String get formattedSize {
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] as Map<String, dynamic>?;
    return NoteModel(
      id: json['id'] as String,
      classId: json['class_id'] as String,
      title: json['title'] as String,
      subject: json['subject'] as String,
      description: json['description'] as String?,
      fileUrl: json['file_url'] as String,
      fileName: json['file_name'] as String,
      fileType: json['file_type'] as String,
      fileSizeBytes: (json['file_size_bytes'] as num).toInt(),
      uploadedBy: json['uploaded_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      uploaderName: (profile?['full_name'] as String?) ?? 'Classmate',
    );
  }
}
