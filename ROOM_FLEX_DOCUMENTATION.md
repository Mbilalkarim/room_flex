# Room Flex - Project Documentation

## Project Overview
**Room Flex** is a comprehensive Property and Tenant Management System designed to streamline the management of rental properties (hostels, apartments, commercial spaces). It provides a unified platform for property owners (Admins), managers (Staff), and residents (Tenants) to handle everything from onboarding to rent payments and maintenance issues.

## Core Purpose
The primary goal of Room Flex is to automate the manual processes involved in property management, including:
- Tracking property and room availability.
- Managing tenant onboarding and contract documentation.
- Automating rent collection and payment tracking.
- Facilitating maintenance requests and resolution.
- Enhancing communication between owners and tenants.

## User Roles & Permissions

### 1. Admin (Super Admin)
The Admin has full control over the system and can access all features.
- **Full System Management**: Can add, edit, and delete properties, tenants, and staff.
- **Financial Oversight**: Full access to revenue reports, payment history, and financial stats.
- **Reporting**: Access to detailed analytics and system-wide reports.
- **Configuration**: Manage overall system settings and global data.

### 2. Manager / Staff
Managers are assigned specific properties by the Admin and have operational permissions. They are redirected to the **Admin Dashboard** with restricted visibility based on their assigned permissions.
- **Property Operations**: View assigned properties and manage unit availability.
- **Tenant Management**: Onboard new tenants, edit details, and handle checkout procedures.
- **Payment Handling**: Mark payments as received, approve payment proofs, and track dues.
- **Maintenance & Complaints**: Assign repairs, update status of maintenance tasks, and resolve tenant complaints.
- **Utilities**: Add utility meter readings (electricity, water) for assigned units.

### 3. Tenant
Tenants have restricted access, limited only to their own residency details. They are redirected to the **Tenant Dashboard**.
- **Residency Dashboard**: View current stay details, room/bed information, and contract duration.
- **Payment Portal**: View monthly rent status, payment history, and download receipts.
- **Complaint Management**: Raise new maintenance or service issues and track their resolution status.
- **Document Access**: View and download digital copies of their rental agreements and IDs.

## What Users Can Do

### For Admins & Managers:
- **Dashboard**: View high-level stats (Monthly Revenue, Total Units, Occupancy Rate).
- **Property Management**: 
    - Create Property profiles (Name, Address, Floors).
    - Manage Rooms and Beds within each property.
- **Tenant Management**:
    - Onboard tenants with profile photos, IDs, and contract dates.
    - Track "Stay Progress" (Contract Start vs End).
- **Financials**:
    - Track "Paid" vs "Pending" rent for the current month.
    - Generate recent activity logs for all financial transactions.
- **Maintenance**:
    - Monitor "Scheduled", "In Progress", and "Completed" maintenance tasks.
- **Communication & Announcements**:
    - Post updates to the **Community Board** for specific properties.
    - Issue formal **Warnings** to tenants for policy violations.
    - View and manage the system-wide **Activity Log**.
- **Settings**:
    - Manage personal profile settings.
    - Configure application preferences (Language, Currency).

### For Tenants:
- **Self-Service Dashboard**: Instantly see if rent is paid or outstanding.
- **Property Details**: View owner details and contact them directly via phone/message.
- **Submit Complaints**: Report issues (plumbing, electricity, etc.) with description and photos.
- **Community Board**: View announcements and notices from the property management.
- **Notification List**: Access a dedicated history of all personal alerts and updates.
- **Contract Viewing**: See contract start/end dates and stay progress bar.
- **Settings**:
    - Manage personal profile settings.
    - Configure application preferences (Language, Currency).

## What Users Cannot Do (Constraints)
- **Tenants**: Cannot see other tenants' data, cannot edit property details, cannot access financial reports.
- **Managers**: Cannot delete properties or add new staff members (unless specifically granted by Admin).
- **Data Integrity**: Rent amounts and contract dates once approved can only be modified with high-level permissions.

## Technical Implementation Notes

### Pagination
To ensure high performance with large datasets, all list-based views (Tenants, Properties, Payments, Complaints) implement server-side pagination.
- **Standard Parameters**: `page` (current page number) and `limit` (items per page).
- **Total Counts**: API responses include metadata for total items and total pages.

### Settings & Preferences
Users can tailor the application experience through a centralized Settings feature:
- **Language**: Support for English, Hindi, and Urdu.
- **Currency**: Support for multiple currencies (e.g., INR, USD) with dynamic symbol rendering.
- **Persistence**: Preferences are saved to the user profile on the backend and cached locally for offline responsiveness.

## Technical Foundation
- **Platform**: Flutter (iOS & Android).
- **Architecture**: Clean Architecture (Separation of Data, Domain, and Presentation layers).
- **State Management**: Provider.
- **Navigation**: GoRouter (Deep linking capable).
- **Networking**: Dio with generic response handling and interceptors.
- **Responsiveness**: Sizer package for multi-screen support.
