package com.acadex.app.data.models

data class AppNotification(
    val id: String = "",
    val userId: String = "",
    val title: String = "",
    val message: String = "",
    val type: NotificationType = NotificationType.ANNOUNCEMENT,
    val senderId: String? = null,
    val senderName: String? = null,
    val broadcastTarget: String? = null,
    val relatedItemId: String? = null,
    val relatedItemType: String? = null,
    val isRead: Boolean = false,
    val createdAt: Long = System.currentTimeMillis()
)

enum class NotificationType(val value: String) {
    ASSIGNMENT("assignment"),
    NOTES("notes"),
    ANNOUNCEMENT("announcement"),
    REMINDER("reminder"),
    SYSTEM("system");

    companion object {
        fun fromValue(value: String) = entries.find { it.value.equals(value, ignoreCase = true) } ?: ANNOUNCEMENT
    }
}

data class NotificationPreferences(
    val userId: String = "",
    val assignmentsEnabled: Boolean = true,
    val notesEnabled: Boolean = true,
    val announcementsEnabled: Boolean = true,
    val remindersEnabled: Boolean = true
)
