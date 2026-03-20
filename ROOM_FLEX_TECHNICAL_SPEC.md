# Room Flex - Technical Specification

## 1. Application Screens & Flow

### General Flow
1. **Splash Screen**: Initial load, checking for authentication status.
2. **Onboarding**: Instruction screens for new users.
3. **Authentication**: Sign In / Signup (with Role selection or Admin Invitation).
4. **Role Redirection**:
    - **Admin/Super Admin** → Redirects to **Admin Dashboard** (Full management access).
    - **Manager/Staff** → Redirects to **Admin Dashboard** (Restricted visibility and functionality based on assigned property permissions).
    - **Tenant** → Redirects to **Tenant Dashboard** (Personal residency data only).

### Admin Screens
- **Admin Dashboard**: Summary of revenue, occupancy, pending dues, and recent activities.
- **Properties List**: View all properties, toggle status.
- **Add Property**: Form to create new property (Name, Floors, Units).
- **Tenants List**: Searchable list of all tenants across all properties.
- **Add Tenant**: Onboarding form with agreement dates and ID uploads.
- **Complaints Overview**: Centralized view of all reported issues.
- **Payment History**: Searchable records of all past transactions.
- **Activity logs**: Audit trail of system changes.
- **Settings Screen**: Manage profile, language, and currency preferences.

### Tenant Screens
- **Tenant Dashboard**: Rent status, stay progress, and quick action buttons.
- **Property Details**: Resident information, owner contact, and documents.
- **My Payments**: Personal payment history and receipt downloads.
- **My Complaints**: List of personal complaints with status tracking.
- **Settings Screen**: Manage profile, language, and currency preferences.

---

## 2. User Journey (Example: New Tenant Onboarding)
1. **Admin/Manager** goes to `Add Tenant` screen.
2. Fills in basic details (Name, Phone, Email, Property, Room).
3. Sets `Contract Start` and `Contract End` dates.
4. Uploads `Tenancy Agreement` and `ID Proof`.
5. **System checks if user exists by email/phone**:
   - **If NEW**: Creates user account, sends invite with temporary password via Email/SMS.
   - **If EXISTS**: Links the new tenancy to the existing user account.
6. **Tenant** logs in (or uses existing session), sees their property details and pending rent.

---

## 3. Database Schema (ERD)

### Users Table
- `id` (PK)
- `name`, `email`, `phone`
- `role` (Admin, Manager, Tenant)
- `profile_image`
- `preferences_id` (FK to UserPreferences)
- `created_at`

### UserPreferences Table
- `id` (PK)
- `user_id` (FK to Users)
- `language` (e.g., 'en', 'hi', 'ur')
- `currency` (e.g., 'INR', 'USD')
- `notifications_enabled` (Boolean)

### Properties Table
- `id` (PK)
- `name`, `address`
- `owner_id` (FK to Users)
- `image_url`
- `total_floors`, `total_units`

### Units Table (Rooms/Beds)
- `id` (PK)
- `property_id` (FK)
- `unit_number`, `type` (1BHK, Studio, Bed A, etc.)
- `status` (Occupied, Vacant, Maintenance)

### Tenants Table
- `id` (PK)
- `user_id` (FK to Users)
- `property_id` (FK), `unit_id` (FK)
- `rent_amount`, `security_deposit`
- `contract_start`, `contract_end`
- `status` (Active, Checked-out, Evicted)

### Payments Table
- `id` (PK)
- `tenant_id` (FK)
- `amount`, `status` (Paid, Pending, Failed)
- `payment_date`, `type` (Rent, Electricity, Maintenance)
- `transaction_id`, `proof_url`

### Complaints Table
- `id` (PK)
- `tenant_id` (FK)
- `property_id` (FK)
- `title`, `description`, `category`
- `status` (Open, In-Progress, Resolved)
- `image_urls`

---

## 4. API & Backend Requirements

### 1. Authentication & Profile Services
- `POST /login`: Authenticate users and return JWT + Role info.
- `POST /signup`: Register new users.
- `GET /profile`: Fetch current user's profile and preferences.
- `PATCH /profile/settings`: Update language, currency, and notification preferences.

### 2. Manager Management (Admin Only)
- `GET /managers?page=1&limit=10`: List all managers (Paginated).
- `POST /managers`: Create and invite a new manager.
- `GET /managers/{id}`: View manager details and assigned properties.
- `PUT /managers/{id}`: Update manager details and permissions.
- `DELETE /managers/{id}`: Revoke manager access.

### 3. Property & Unit Services
- `GET /properties?page=1&limit=10`: List properties (Paginated).
- `POST /properties`: Create new property.
- `GET /properties/{id}`: View property details.
- `PUT /properties/{id}`: Update property info.
- `DELETE /properties/{id}`: Delete property (soft delete recommended).
- `GET /properties/{id}/units`: List all units/rooms for a property.
- `PATCH /units/{unit_id}/status`: Update room availability (Occupied/Vacant/Maintenance).

### 4. Tenant Management
- `GET /tenants?page=1&limit=10`: List tenants (Paginated).
- `POST /tenants`: Onboard new tenant.
- `GET /tenants/{id}`: View tenant profile and history.
- `PUT /tenants/{id}`: Update tenant details (Contact info, etc.).
- `POST /tenants/{id}/checkout`: Process tenant move-out.
- `DELETE /tenants/{id}`: Remove tenant record.

### 5. Financial Services
- `GET /payments?page=1&limit=10&status=paid`: Fetch transactions (Paginated & Filterable).
- `POST /payments/mark-paid`: Admin/Manager manual entry.
- `POST /payments/upload-proof`: Tenant proof submission.
- `PUT /payments/{id}`: Edit transaction details.
- `DELETE /payments/{id}`: Void/Delete a payment record.

### 6. Complaint & Maintenance Services
- `GET /complaints?page=1&limit=10&status=open`: Fetch complaints (Paginated & Filterable).
- `POST /complaints`: Create complaint (Tenant).
- `GET /complaints/{id}`: View complaint progress.
- `PATCH /complaints/{id}/status`: Update status (Manager/Admin).
- `DELETE /complaints/{id}`: Delete complaint record.
- `POST /maintenance/schedule`: Create maintenance task.
- `PUT /maintenance/{id}`: Update task details.

### 7. Communication & Community Board
- `GET /announcements?page=1&limit=10`: List property announcements (Paginated).
- `POST /admin/announcements`: Create a new announcement (Admin only).
- `GET /notifications?page=1&limit=20`: List user notifications (Paginated).
- `PATCH /notifications/{id}/read`: Mark notification as read.
- `GET /warnings?page=1&limit=10`: List warnings (Paginated).
- `POST /admin/warnings`: Issue a warning to a tenant (Admin only).

### 8. Storage & Media
- **Cloud Storage (AWS S3 / Google Cloud Storage)**:
    - Required for user profiles, property images, payment proofs, and identity documents.

### 9. Notification & Communication System
- **FCM (Firebase Cloud Messaging)**:
    - Push notifications for rent dues, payment status, complaint updates, and new announcements.
- **In-App Hub**:
    - Centralized "Notification List" to store message history.
    - "Community Board" for persistent broadcast visibility.

### 10. Cron Jobs / Background Services
- **Rent Generation**: Automatic generation of monthly rent invoices on the 1st of every month.
- **Late Fees**: Automated calculation of late fees for overdue payments.
- **Contract Expiry**: Alerts for contracts expiring within 30 days.
