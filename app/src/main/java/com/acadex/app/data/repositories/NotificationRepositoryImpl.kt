package com.acadex.app.data.repositories

import android.util.Log
import com.acadex.app.core.auth.SessionManager
import com.acadex.app.core.constants.AppConstants
import com.acadex.app.data.models.*
import com.acadex.app.data.remote.SupabaseApiService
import com.google.gson.Gson
import com.google.gson.JsonObject
import kotlinx.coroutines.*
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.flow
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.Response
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import java.text.SimpleDateFormat
import java.util.*
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class NotificationRepositoryImpl @Inject constructor(
    private val supabaseApiService: SupabaseApiService,
    private val sessionManager: SessionManager,
    private val okHttpClient: OkHttpClient
) : NotificationRepository {

    companion object {
        private const val TAG = "NotificationRepository"
        private const val SUPABASE_API_KEY = AppConstants.SUPABASE_API_KEY
    }

    private val _notifications = MutableStateFlow<List<AppNotification>>(emptyList())
    private val refreshTrigger = MutableStateFlow(System.currentTimeMillis())
    
    private var webSocket: WebSocket? = null
    private var isRealtimeActive = false
    private val gson = Gson()
    private val repositoryScope = CoroutineScope(Dispatchers.IO + SupervisorJob())

    private fun triggerRefresh() {
        refreshTrigger.value = System.currentTimeMillis()
    }

    override fun getNotificationsFlow(): Flow<List<AppNotification>> = flow {
        var lastFetchedTime = 0L
        while (true) {
            val triggerTime = refreshTrigger.value
            val currentTime = System.currentTimeMillis()
            if (triggerTime > lastFetchedTime || currentTime - lastFetchedTime >= 30_000) {
                lastFetchedTime = currentTime
                val token = sessionManager.getAccessToken()
                val userId = sessionManager.getUserId()
                if (token != null && userId != null) {
                    runCatching {
                        supabaseApiService.getNotifications(
                            SUPABASE_API_KEY,
                            "Bearer $token",
                            "eq.$userId"
                        )
                    }.onSuccess { dtos ->
                        val mapped = dtos.map { it.toDomain() }
                        _notifications.value = mapped
                        emit(mapped)
                    }.onFailure { exception ->
                        Log.e(TAG, "Failed to fetch notifications", exception)
                        emit(_notifications.value)
                    }
                } else {
                    emit(emptyList())
                }
            }
            delay(1000)
        }
    }

    override fun getUnreadCountFlow(): Flow<Int> = flow {
        while (true) {
            emit(_notifications.value.count { !it.isRead })
            delay(1000)
        }
    }

    override suspend fun loadNotifications(): Result<Unit> {
        val token = sessionManager.getAccessToken() ?: return Result.failure(Exception("Not logged in"))
        val userId = sessionManager.getUserId() ?: return Result.failure(Exception("No user ID"))
        return runCatching {
            val dtos = supabaseApiService.getNotifications(
                SUPABASE_API_KEY,
                "Bearer $token",
                "eq.$userId"
            )
            _notifications.value = dtos.map { it.toDomain() }
            triggerRefresh()
        }
    }

    override suspend fun markAsRead(notificationId: String): Result<Unit> {
        val token = sessionManager.getAccessToken() ?: return Result.failure(Exception("Not logged in"))
        return runCatching {
            supabaseApiService.markNotificationRead(
                SUPABASE_API_KEY,
                "Bearer $token",
                "eq.$notificationId",
                mapOf("is_read" to true)
            )
            _notifications.value = _notifications.value.map {
                if (it.id == notificationId) it.copy(isRead = true) else it
            }
            triggerRefresh()
        }
    }

    override suspend fun markAllAsRead(): Result<Unit> {
        val token = sessionManager.getAccessToken() ?: return Result.failure(Exception("Not logged in"))
        val userId = sessionManager.getUserId() ?: return Result.failure(Exception("No user ID"))
        return runCatching {
            supabaseApiService.markAllNotificationsRead(
                SUPABASE_API_KEY,
                "Bearer $token",
                "eq.$userId",
                mapOf("is_read" to true)
            )
            _notifications.value = _notifications.value.map { it.copy(isRead = true) }
            triggerRefresh()
        }
    }

    override suspend fun deleteNotification(notificationId: String): Result<Unit> {
        val token = sessionManager.getAccessToken() ?: return Result.failure(Exception("Not logged in"))
        return runCatching {
            supabaseApiService.deleteNotification(
                SUPABASE_API_KEY,
                "Bearer $token",
                "eq.$notificationId"
            )
            _notifications.value = _notifications.value.filter { it.id != notificationId }
            triggerRefresh()
        }
    }

    override suspend fun createNotificationsForBroadcast(
        title: String,
        message: String,
        type: String,
        broadcastTarget: String,
        createdBy: String
    ): Result<Unit> {
        // Automatic notification creation is handled directly in Supabase via database triggers.
        // Returning success directly.
        return Result.success(Unit)
    }

    override suspend fun getPreferences(): Result<NotificationPreferences> {
        val token = sessionManager.getAccessToken() ?: return Result.failure(Exception("Not logged in"))
        val userId = sessionManager.getUserId() ?: return Result.failure(Exception("No user ID"))
        return runCatching {
            val dtos = supabaseApiService.getNotificationPreferences(
                SUPABASE_API_KEY, "Bearer $token", "eq.$userId"
            )
            dtos.firstOrNull()?.toDomain() ?: NotificationPreferences(userId = userId)
        }
    }

    override suspend fun savePreferences(prefs: NotificationPreferences): Result<Unit> {
        val token = sessionManager.getAccessToken() ?: return Result.failure(Exception("Not logged in"))
        val userId = sessionManager.getUserId() ?: return Result.failure(Exception("No user ID"))
        return runCatching {
            supabaseApiService.upsertNotificationPreferences(
                SUPABASE_API_KEY, "Bearer $token",
                body = NotificationPreferencesDto(
                    userId = userId,
                    assignmentsEnabled = prefs.assignmentsEnabled,
                    notesEnabled = prefs.notesEnabled,
                    announcementsEnabled = prefs.announcementsEnabled,
                    remindersEnabled = prefs.remindersEnabled
                )
            )
        }
    }

    override suspend fun startRealtimeSync() {
        if (isRealtimeActive) return
        isRealtimeActive = true
        connectWebSocket()
    }

    override fun stopRealtimeSync() {
        isRealtimeActive = false
        webSocket?.close(1000, "User stopped sync")
        webSocket = null
    }

    private fun connectWebSocket() {
        if (!isRealtimeActive) return

        val token = sessionManager.getAccessToken() ?: return
        val wsUrl = "${AppConstants.SUPABASE_BASE_URL.replace("https://", "wss://")}realtime/v1/websocket?apikey=${AppConstants.SUPABASE_API_KEY}&token=$token&vsn=1.0.0"

        val request = Request.Builder().url(wsUrl).build()

        webSocket = okHttpClient.newWebSocket(request, object : WebSocketListener() {
            var heartbeatJob: Job? = null

            override fun onOpen(webSocket: WebSocket, response: Response) {
                Log.d(TAG, "WebSocket Realtime connection opened")
                
                // Join Phoenix Channel for notifications table insert events
                val joinMessage = mapOf(
                    "topic" to "realtime:public:notifications",
                    "event" to "phx_join",
                    "payload" to mapOf(
                        "config" to mapOf(
                            "postgres_changes" to listOf(
                                mapOf(
                                    "event" to "INSERT",
                                    "schema" to "public",
                                    "table" to "notifications"
                                )
                            )
                        )
                    ),
                    "ref" to "1"
                )
                webSocket.send(gson.toJson(joinMessage))

                // Send heartbeat every 25 seconds to keep connection alive
                heartbeatJob = repositoryScope.launch {
                    var ref = 2
                    while (isRealtimeActive) {
                        delay(25000)
                        val heartbeat = mapOf(
                            "topic" to "phoenix",
                            "event" to "heartbeat",
                            "payload" to emptyMap<String, Any>(),
                            "ref" to ref.toString()
                        )
                        webSocket.send(gson.toJson(heartbeat))
                        ref++
                    }
                }
            }

            override fun onMessage(webSocket: WebSocket, text: String) {
                Log.d(TAG, "WebSocket Realtime message: $text")
                runCatching {
                    val root = gson.fromJson(text, JsonObject::class.java)
                    val event = root.get("event")?.asString
                    if (event == "postgres_changes") {
                        val payload = root.getAsJsonObject("payload")
                        val data = payload?.getAsJsonObject("data")
                        val record = data?.getAsJsonObject("record")
                        if (record != null) {
                            val dto = gson.fromJson(record, NotificationDto::class.java)
                            val currentUserId = sessionManager.getUserId()
                            // Verify recipient matching (RLS)
                            if (dto.userId == currentUserId) {
                                val domainNotif = dto.toDomain()
                                val currentList = _notifications.value.toMutableList()
                                if (currentList.none { it.id == domainNotif.id }) {
                                    currentList.add(0, domainNotif)
                                    _notifications.value = currentList
                                    triggerRefresh()
                                    Log.d(TAG, "Realtime notification added: ${domainNotif.title}")
                                }
                            }
                        }
                    }
                }.onFailure {
                    Log.e(TAG, "Error parsing realtime socket message", it)
                }
            }

            override fun onClosed(webSocket: WebSocket, code: Int, reason: String) {
                Log.d(TAG, "WebSocket Realtime closed: $reason")
                heartbeatJob?.cancel()
                reconnect()
            }

            override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {
                Log.e(TAG, "WebSocket Realtime error", t)
                heartbeatJob?.cancel()
                reconnect()
            }

            private fun reconnect() {
                if (isRealtimeActive) {
                    repositoryScope.launch {
                        delay(5000)
                        Log.d(TAG, "Reconnecting WebSocket...")
                        connectWebSocket()
                    }
                }
            }
        })
    }

    // --- DTO Mappers ---

    private fun NotificationDto.toDomain(): AppNotification {
        val parsedTime = parseIsoTimestamp(createdAt)
        return AppNotification(
            id = id ?: UUID.randomUUID().toString(),
            userId = userId,
            title = title,
            message = message,
            type = NotificationType.fromValue(type),
            senderId = senderId,
            senderName = senderName,
            broadcastTarget = broadcastTarget,
            relatedItemId = relatedItemId,
            relatedItemType = relatedItemType,
            createdAt = parsedTime,
            isRead = isRead
        )
    }

    private fun NotificationPreferencesDto.toDomain() = NotificationPreferences(
        userId = userId,
        assignmentsEnabled = assignmentsEnabled,
        notesEnabled = notesEnabled,
        announcementsEnabled = announcementsEnabled,
        remindersEnabled = remindersEnabled
    )

    private fun parseIsoTimestamp(isoString: String?): Long {
        if (isoString.isNullOrBlank()) return System.currentTimeMillis()
        return try {
            val sdf = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.US)
            sdf.timeZone = TimeZone.getTimeZone("UTC")
            sdf.parse(isoString.take(19))?.time ?: System.currentTimeMillis()
        } catch (e: Exception) {
            System.currentTimeMillis()
        }
    }
}
