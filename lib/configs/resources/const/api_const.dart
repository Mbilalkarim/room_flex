class ApiConfig {
  // ✅ Update this IP to match your server (dev: local network IP, prod: domain)
  static String baseUrl = "https://leasio.app/api";

  // ─────────────── Authentication ───────────────
  static String login =
      "$baseUrl/auth/login"; // POST {identifier, password, device_id, platform}
  static String register = "$baseUrl/auth/signup"; // POST
  static String logout = "$baseUrl/auth/logout"; // POST (needs Bearer token)
  static String getProfile = "$baseUrl/profile"; // GET
  static String updateSettings = "$baseUrl/profile/settings"; // PATCH

  // Password reset (implement in backend if not present)
  static String forgotPassword =
      "$baseUrl/auth/forgot-password"; // POST {email}
  static String resetPassword =
      "$baseUrl/auth/reset-password"; // POST {email, token, password}
  static String sendOtp = "$baseUrl/auth/send-otp"; // POST (fallback)
  static String verifyOtp = "$baseUrl/auth/verify-otp"; // POST (fallback)

  // ─────────────── Dashboard ───────────────
  static String dashboardStats = "$baseUrl/dashboard/stats"; // GET
  static String adminDashboardStats = "$baseUrl/admin/dashboard/stats"; // GET
  static String dashboardRevenue = "$baseUrl/admin/dashboard/revenue"; // GET
  static String dashboardPropertyDistribution =
      "$baseUrl/admin/dashboard/property-distribution"; // GET
  static String dashboardPropertyPerformance =
      "$baseUrl/admin/dashboard/property-performance"; // GET
  static String dashboardOccupancyTrends =
      "$baseUrl/admin/dashboard/occupancy-trends"; // GET
  static String activityLogs = "$baseUrl/activity-logs"; // GET

  // ─────────────── Sessions & FCM ───────────────
  static String fcmToken = "$baseUrl/sessions/fcm-token"; // PATCH {fcm_token}
  static String sessions = "$baseUrl/sessions"; // GET
  static String revokeOtherSessions = "$baseUrl/sessions/revoke-others"; // POST

  // ─────────────── Properties ───────────────
  static String properties = "$baseUrl/properties"; // GET / POST
  static String propertyDetail(String id) => "$baseUrl/properties/$id"; // GET
  static String updateProperty(String id) => "$baseUrl/properties/$id"; // PUT
  static String deleteProperty(String id) =>
      "$baseUrl/properties/$id"; // DELETE
  static String propertyUnits(String id) =>
      "$baseUrl/properties/$id/units"; // GET
  static String generateHierarchy(String id) =>
      "$baseUrl/properties/$id/hierarchy/generate"; // POST

  // ─────────────── Units ───────────────
  static String units = "$baseUrl/units"; // POST
  static String unitDetail(String id) => "$baseUrl/units/$id/complete"; // GET
  static String updateUnit(String id) => "$baseUrl/units/$id"; // PUT
  static String deleteUnit(String id) => "$baseUrl/units/$id"; // DELETE
  static String updateUnitStatus(String id) =>
      "$baseUrl/units/$id/status"; // PATCH

  // ─────────────── Tenants ───────────────
  static String tenants = "$baseUrl/tenants"; // GET / POST
  static String tenantDetails(String id) => "$baseUrl/tenants/$id"; // GET
  static String updateTenant(String id) => "$baseUrl/tenants/$id"; // PUT
  static String deleteTenant(String id) => "$baseUrl/tenants/$id"; // DELETE
  static String checkoutTenant(String id) =>
      "$baseUrl/tenants/$id/checkout"; // POST

  // ─────────────── Payments ───────────────
  static String payments = "$baseUrl/payments"; // GET
  static String paymentDetail(String id) => "$baseUrl/payments/$id"; // GET
  static String markPaymentPaid = "$baseUrl/payments/mark-paid"; // POST
  static String verifyPayment(String id) =>
      "$baseUrl/payments/$id/verify"; // PATCH
  static String uploadPaymentProof(String id) =>
      "$baseUrl/payments/$id/upload-proof"; // POST

  // ─────────────── Complaints ───────────────
  static String complaints = "$baseUrl/complaints"; // GET / POST
  static String complaintDetail(String id) => "$baseUrl/complaints/$id"; // GET
  static String updateComplaintStatus(String id) =>
      "$baseUrl/complaints/$id/status"; // PATCH
  static String deleteComplaint(String id) =>
      "$baseUrl/complaints/$id"; // DELETE

  // ─────────────── Announcements ───────────────
  static String announcements = "$baseUrl/announcements"; // GET / POST
  static String updateAnnouncement(String id) =>
      "$baseUrl/announcements/$id"; // PUT
  static String deleteAnnouncement(String id) =>
      "$baseUrl/announcements/$id"; // DELETE

  // ─────────────── Notifications ───────────────
  static String notifications = "$baseUrl/notifications"; // GET
  static String markNotificationRead(String id) =>
      "$baseUrl/notifications/$id/read"; // PATCH
  static String markAllNotificationsRead =
      "$baseUrl/notifications/mark-all-read"; // POST

  // ─────────────── Warnings ───────────────
  static String warnings = "$baseUrl/warnings"; // GET / POST
  static String acknowledgeWarning(String id) =>
      "$baseUrl/warnings/$id/acknowledge"; // PATCH

  // ─────────────── Maintenance ───────────────
  static String maintenance = "$baseUrl/maintenance"; // GET
  static String scheduleMaintenance = "$baseUrl/maintenance/schedule"; // POST
  static String maintenanceDetail(String id) =>
      "$baseUrl/maintenance/$id"; // GET
  static String updateMaintenance(String id) =>
      "$baseUrl/maintenance/$id"; // PUT
  static String deleteMaintenance(String id) =>
      "$baseUrl/maintenance/$id"; // DELETE

  // ─────────────── File Uploads ───────────────
  static String uploadProfileImage = "$baseUrl/uploads/profile-image";
  static String uploadPaymentProofFile = "$baseUrl/uploads/payment-proof";
  static String uploadIdProof = "$baseUrl/uploads/id-proof";
  static String uploadAgreement = "$baseUrl/uploads/agreement";
  static String uploadComplaintImages = "$baseUrl/uploads/complaint-images";
  static String uploadPropertyImages = "$baseUrl/uploads/property-images";
}
