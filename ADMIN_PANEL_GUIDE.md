# 🦅 Room Flex Admin Panel Guide

This document details every page in the Room Flex Admin Panel (`/room_flex_admin`) and provides instructions on how to start the application.

## 🛠️ 1. PREREQUISITES

Before starting, ensure you have the following installed on your system:

- **PHP 8.2+**: (You have this installed)
- **Composer**: Dependency manager for PHP. [Download here](https://getcomposer.org/download/)
- **Node.js & npm**: Required for the frontend. [Download here](https://nodejs.org/)

> [!TIP]
> If you get an error saying `'composer' is not recognized`, it means you need to install Composer from the link above and restart your terminal.

---

## 🚀 2. QUICK START GUIDE

To start the application and setup the database, follow these steps in order:

### Step 1: Backend & Database Setup
1. **Navigate to API directory**: `cd room_flex_api`
2. **Install dependencies**: `php composer.phar install` (I have downloaded this for you)
3. **Initialize Database**: `php artisan migrate:fresh --seed`
4. **Start Server**: `php artisan serve`
*Runs at http://localhost:8000*

### Step 2: Frontend (Admin Panel)
1. **Navigate to Admin directory**: `cd room_flex_admin`
2. **Install dependencies**: `npm install` (if not already done)
3. **Start Development Server**: `npm run dev`
*Runs at http://localhost:5173*

---

## 💾 3. DATABASE MANAGEMENT

The project uses **SQLite** for easy local development.

- **Storage Location**: `room_flex_api/database/database.sqlite`
- **Initial Setup/Reset**: To wipe the database and start with fresh seed data:
  ```bash
  php artisan migrate:fresh --seed
  ```
- **Apply New Migrations**: If new tables are added:
  ```bash
  php artisan migrate
  ```

---

## 🔑 4. DEFAULT CREDENTIALS

Use these to login for testing (after running `php artisan migrate:fresh --seed`):

| Role | Email | Password |
| :--- | :--- | :--- |
| **Super Admin** | `superadmin@roomflex.com` | `password123` |
| **Property Owner** | `owner@roomflex.com` | `password123` |
| **Property Manager** | `manager@roomflex.com` | `password123` |
| **Tenant** | `ahmed.khan@example.com` | `password123` |

---

## 5. 📊 Intelligence Dashboard
**Path**: `/`  
**Purpose**: Central command center for operational metrics and analytics.

### Header Controls
- **Date Range Picker**: Selects the time period for all analytics (Start Date - End Date).
- **Refresh Activity (`Activity` Icon)**: Force-refreshes all dashboard statistics immediately.

### Stats & Analytics
- **Stat Cards**: Display live metrics (Gross Revenue, Active Units, Total Tenants, Operating Margin).
- **Portfolio Cashflow (Area Chart)**: Visualizes Revenue vs. Expenditures over time.
- **Market Leaders (Leaderboard)**: Ranks properties by revenue and occupancy.
- **Occupancy Velocity (Line Chart)**: Tracks occupancy trends over the selected period.
- **Maintenance Flux**: Quick-view of Pending Requests vs. Active Repairs.

---

## 6. 🏢 Portfolio Studio (Properties)
**Path**: `/properties`  
**Purpose**: Manage real estate assets, structural hierarchy, and unit inventory.

### Header & Search
- **Add New Property**: Opens `PropertyFormModal` to create a new building profile.
- **Search Bar**: Filters properties by name or address in real-time.

### Property Card Actions
- **Edit (`Pencil`)**: Opens the edit modal to update property details (Name, Address, Type).
- **Delete (`Trash2`)**: Permanently removes the property and all associated units (Requires confirmation).
- **View Units (`Eye`)**: Navigates to the **Property Detail Page** for deep inspection.
- **Manage Units (`Building`)**: Opens `UnitManagementModal` for quick ADD/EDIT/DELETE of units without leaving the grid.
- **Generate Hierarchy (`Layers`)**: Opens `HierarchyBuilderModal` to auto-generate floors and units based on a pattern (e.g., "Floor 1 has 5 units").

---

## 7. 🏗️ Property Detail View
**Path**: `/properties/:id`  
**Purpose**: Deep-dive into a specific property, featuring an interactive floor plan.

### Navigation & Actions
- **Back to Overview**: Returns to the main Properties list.
- **Share (`Share2`)**: Copies the property portfolio link (Mock).
- **More Options (`MoreVertical`)**: Dropdown for additional actions.

### Interactive Tools
- **Floor Plan Section**: Visual grid of all units, organized by floor.
    - **Click Unit**: Opens the **Unit Detail Panel** on the right side.
- **Unit Detail Panel**:
    - **Assign Tenant**: Opens `TenantFormModal` pre-filled with this unit.
    - **Edit Status**: Toggle unit status (Available/Occupied/Maintenance).
    - **View History**: Shows past tenants and maintenance logs.

---

## 8. 👥 Resident CRM (Tenants)
**Path**: `/tenants`  
**Purpose**: Lifecycle management of tenants from onboarding to move-out.

### Header & Actions
- **Onboard New Tenant**: Opens `TenantFormModal` to register a new resident.
- **Search Bar**: Filters tenants by Name, Email, or Room Number.

### Tenant List Actions
- **Toggle Status (`Active/Moved Out`)**: One-click action to activate or deactivate a tenant's lease.
- **Edit (`Edit2`)**: Updates tenant contact info and lease terms.
- **View Profile (`ArrowRight`)**: Navigates to the full tenant profile (Future scope).

---

## 9. 🛠️ Maintenance Desk
**Path**: `/maintenance`  
**Purpose**: Track repairs, assign tasks to staff, and monitor resolution times.

### Header & Filters
- **Schedule Repair**: Opens `ScheduleTaskModal` to create a new ticket.
- **Search Bar**: Finds tickets by Title, Property, or Room.
- **Status Pills**: Filters list by `All`, `Pending`, `Scheduled`, `In Progress`, `Completed`.

### Ticket Card Actions
- **More (`MoreVertical`)**: Options to Edit or Cancel the ticket.
- **View Details (`ArrowRight`)**: Opens the full ticket thread.

---

## 10. 🚨 Complaints & Issues
**Path**: `/complaints`  
**Purpose**: Handle tenant-reported grievances and rapid-response issues.

### Header & Filters
- **File Complaint**: Opens `ComplaintModal` (Admin can file on behalf of a tenant).
- **Search Bar**: Search complaints details.
- **Status Filters**: `Pending`, `Resolved`, `Rejected`.

### List Actions
- **Status Badge**: Visual indicator of urgency (Low/Medium/High/Urgent).
- **View Thread (`ArrowRight`)**: Opens the detailed complaint view to reply or change status.

---

## 11. 💳 Financials (Payments)
**Path**: `/payments`  
**Purpose**: Ledger of all incoming rent and outgoing expenses.

### Header & Actions
- **Export CSV (`Download`)**: Downloads the current view as a `.csv` file.
- **Record Manual Payment (`Wallet`)**: Opens a modal to log a cash/offline payment manually.
- **Search Bar**: Search transactions by Reference ID or Tenant Name.

### Transaction Row Actions
- **Download Receipt (`Download`)**: Generates and downloads a PDF receipt for the specific transaction.
- **More (`MoreVertical`)**: View full transaction metadata.

---

## 12. 👥 Users Management
**Path**: `/users`  
**Purpose**: Manage system administrators, managers, and staff access.

### Header & Actions
- **Add User**: Opens `UserFormModal` to invite a new system user.
- **Search Bar**: Filter users by Name.
- **Role Filter**: Dropdown to filter by `Admin`, `Manager`, or `Tenant`.

### User Row Actions
- **Edit (`Pencil`)**: Update user details and role.
- **Delete (`Trash2`)**: Revoke access and remove the user.

---

## 13. 🛡️ Identity (Profile)
**Path**: `/profile`  
**Purpose**: Manage personal credentials and security sessions.

### Actions
- **Upload Photo (`Camera`)**: Click the avatar to upload a new profile picture.
- **Update Information**: Saves changes to Email/Phone.
- **Active Sessions**:
    - **Revoke (`LogOut`)**: Terminates a specific session on another device.
    - **Revoke All Others**: Immediate kill-switch for all other active sessions.

---

## 14. ⚙️ Global Settings
**Path**: `/settings`  
**Purpose**: System-wide configuration.

### Actions
- **Save Changes (`Save`)**: Persists selected language, currency, and notification preferences.
- **Language Selector**: Toggles interface language (English, Hindi, Urdu).
- **Currency Selector**: Toggles system currency (INR, USD, AED).
- **Security Audit**: Triggers a system integrity check (Mock).

---
