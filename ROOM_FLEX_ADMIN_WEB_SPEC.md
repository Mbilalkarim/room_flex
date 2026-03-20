# Room Flex Enterprise Admin Panel - Specification v2.0

## 🌌 Overview
Room Flex is transitioning from a simple property manager to an **Enterprise-Grade Multi-Tenant SaaS Platform**. The admin panel is the "Mission Control" that serves as the bridge between platform operators, business owners, and operational staff.

---

## 🏛️ System Architecture: The 3-Tier Hierarchy

### 1. 🌐 Super Admin (Platform Operator)
*Target: System administrators overseeing the SaaS business.*
- **Ecosystem Analytics**: Global revenue, active ownerships, platform-wide occupancy.
- **Owner Onboarding**: Create and manage Property Owners (Admins).
- **Subscription Engine**: Manage pricing tiers and feature access for Owners.
- **Global Audit Trail**: Monitor critical actions across the entire platform.
- **Asset Library**: Global templates for announcements and notifications.

### 2. 💼 Business Owner (Admin/Portfolio Manager)
*Target: Real estate business owners with one or many properties.*
- **Business Dashboard**: Net profit calculations, expense tracking, and ROI analysis.
- **Portfolio Studio**: Full CRUD for Buildings, Floors, and Units.
- **Staff Control (RBAC)**: 
    - Hire Managers.
    - **Granular Permissions**: Define exactly what each manager can do (e.g., "Manager X can edit tenants but not delete properties").
- **Financial Gateway**: Verification of rent receipts and security deposit management.

### 3. 🛠️ Property Manager (Operations Staff)
*Target: Staff hired by Owners to manage day-to-day tasks.*
- **Operational Hub**: Scoped strictly to assigned properties.
- **Task Management**: Maintenance tickets, tenant check-ins, and late payment follow-ups.
- **Interaction Log**: Record every interaction with tenants for historical accountability.

---

## 🎨 Technical & Design Standards

### Design Language
- **Authenticity**: Avoid "generic" templates. Use custom-crafted glassmorphism, heavy drop shadows, and deep gradients.
- **Responsiveness**: "Desktop-First, Mobile-Optimized". Full functionality must exist on both.
- **Animations**: 
    - Staggered list loading (Framer Motion).
    - Smooth layout transitions.
    - Micro-interactions on buttons and form inputs.
- **Theming**: Premium Dark and Light modes with HSL color tokens.

### Browser Compatibility
- **Cross-Browser Core**: CSS Variables and Autoprefixer for Chrome, Safari, Edge, and Firefox support.
- **Polyfilled Features**: Ensuring `backdrop-filter` and CSS Grids degrade gracefully and stay functional.

---

## 💡 Innovative Features (Proposed)

### 1. 🧠 AI Occupancy Predictor
- Analyze historical trends to predict when a unit might become vacant.
- Suggest "Dynamic Pricing" for upcoming vacancies to minimize downtime.

### 2. 📑 Smart Lease Generation
- Automatic PDF generation based on unit data and tenant identity.
- Integration with digital signature providers for paperless onboarding.

### 3. 💳 Integrated Payment Disbursement
- Automated transfers from Tenant to Owner, with a platform fee automatically routed to Super Admin.

### 4. 🏘️ Property "Health" Score
- A dynamic score for each property based on tenant satisfaction, maintenance speed, and payment punctuality.

### 5. 🌍 Multi-Localization 2.0
- Auto-currency conversion based on the current user's profile settings (AED, USD, INR supported).
- RTL support for Urdu localization.

---

## 🛠️ Feature Roadmap

### Completed ✅
- [x] Multi-Tier User Role Engine (Super Admin, Owner, Manager).
- [x] Global Data Scoping (Automatic data isolation between Owners).
- [x] Premium Role-Aware Sidebar Navigation.
- [x] Profile & Security Management.
- [x] Multi-Browser Responsive Shell.

### In Progress 🏗️
- [ ] **Granular Manager Rules (RBAC)**: Implementation of permission bitmasks in `manager_property` pivot.
- [ ] **Multi-Persona Analytics**: Distinct dashboard logic for each role level.
- [ ] **Portfolio Studio Refactor**: Advanced UI for managing massive property lists.
- [ ] **Financial Disbursement Flow**.
