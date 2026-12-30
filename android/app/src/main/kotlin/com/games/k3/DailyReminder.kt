package com.games.k3

import android.app.*
import android.content.*
import android.os.Build

class DailyReminder : BroadcastReceiver() {
    companion object {
        private const val CHANNEL = "daily_gift"
        private const val ALARM = "com.games.k3.REMIND"
        private const val ID = 731
        private const val DAY = 86400000L
        private fun day(now: Long) = (now + 7 * 3600000L) / DAY
        private fun prefs(c: Context) = c.getSharedPreferences(CHANNEL, Context.MODE_PRIVATE)
        private fun notifications(c: Context) = c.getSystemService(NotificationManager::class.java)
        private fun intent(c: Context) = PendingIntent.getBroadcast(
            c, ID, Intent(c, DailyReminder::class.java).setAction(ALARM),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        fun active(c: Context): Boolean {
            val manager = notifications(c)
            return prefs(c).getBoolean("on", false) && manager.areNotificationsEnabled() &&
                (Build.VERSION.SDK_INT < 26 || manager.getNotificationChannel(CHANNEL)?.importance != NotificationManager.IMPORTANCE_NONE)
        }

        fun toggle(c: Context, enabled: Boolean): Boolean {
            if (enabled && Build.VERSION.SDK_INT >= 26) {
                notifications(c).createNotificationChannel(NotificationChannel(
                    CHANNEL, "Hadiah harian", NotificationManager.IMPORTANCE_DEFAULT
                ))
            }
            prefs(c).edit().putBoolean("on", enabled).apply()
            if (!enabled) notifications(c).cancel(ID)
            schedule(c)
            return active(c)
        }

        fun claimed(c: Context, date: Long) {
            prefs(c).edit().putLong("claimed", date).apply()
            notifications(c).cancel(ID)
        }

        private fun schedule(c: Context) {
            val alarm = c.getSystemService(AlarmManager::class.java)
            val pending = intent(c)
            alarm.cancel(pending)
            if (!prefs(c).getBoolean("on", false)) return
            val now = System.currentTimeMillis()
            // 19:00 WIB = 12:00 UTC. Never wake a sleeping phone solely for a reminder.
            val target = day(now) * DAY + 12 * 3600000L
            alarm.set(AlarmManager.RTC, if (target > now) target else target + DAY, pending)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        schedule(context)
        if (intent.action != ALARM || !active(context)) return
        val now = System.currentTimeMillis()
        val date = day(now)
        val store = prefs(context)
        if (now < date * DAY + 12 * 3600000L || store.getLong("sent", -1L) >= date ||
            store.getLong("claimed", -1L) >= date) return
        val open = PendingIntent.getActivity(context, ID,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        val messages = listOf(
            "Ayo masuk ke K3 dan ambil hadiah harianmu sebelum tengah malam!",
            "Ada waktu untuk satu teka-teki? Jangan lupa ambil hadiah hari ini.",
            "Lanjutkan ekspedisimu di K3. Hadiah harian menantimu!"
        )
        val text = messages[(date % messages.size).toInt()]
        @Suppress("DEPRECATION")
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, CHANNEL)
                      else Notification.Builder(context)
        val notification = builder.setSmallIcon(R.drawable.ic_k3_daily)
            .setContentTitle("Kosa Kata Kita").setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setContentIntent(open).setAutoCancel(true)
            .setTimeoutIfSupported((date + 1) * DAY - 7 * 3600000L - now)
            .build()
        try {
            notifications(context).notify(ID, notification)
            store.edit().putLong("sent", date).apply()
        } catch (_: SecurityException) {
            // Permission was revoked after the availability check.
        }
    }

    private fun Notification.Builder.setTimeoutIfSupported(ms: Long): Notification.Builder {
        if (Build.VERSION.SDK_INT >= 26) setTimeoutAfter(ms)
        return this
    }
}
