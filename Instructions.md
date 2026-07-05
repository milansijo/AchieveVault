// # System Instructions: Personal Achievement Tracker

// ## Project Overview

// Build a **personal achievement tracker** for recording academic and personal accomplishments,
// categories, goals, and analytics. The app allows students to monitor their achievement portfolio,
// view achievement history, manage categories, and track progress against personal goals.

// ---

// ## Navigation Structure

// ### Top Navigation Tabs
// - Dashboard (home/default view)
// - Achievements
// - Categories
// - Goals
// - Analytics
// - Reports

// ### Header Elements
// - Dark/Light mode toggle
// - Settings
// - Search
// - Notifications
// - User profile with name and avatar

// ---

// ## Dashboard Page

// ### Key Metrics Section (4 Cards)

// **Card 1: Total Achievements**
// - Display total number of achievements recorded
// - Show count change from last month
// - Indicate if change is positive or negative

// **Card 2: Academic**
// - Display total academic achievements for current month
// - Show percentage change from last month

// **Card 3: Extracurricular**
// - Display total extracurricular achievements for current month
// - Show percentage change from last month

// **Card 4: Certifications & Internships**
// - Display total certifications and internships recorded
// - Show percentage change from last month

// ### Total Achievements Chart
// - Bar chart showing monthly achievements
// - Time period selector (dropdown): This month, Last 3 months, Last 6 months, This year
// - Split data into two categories: Academic and Extracurricular
// - Display months on X-axis (Jan - Dec)
// - Display counts on Y-axis
// - Include legend for Academic vs Extracurricular

// ### Category Chart
// - Donut/pie chart showing achievement distribution by category
// - Display total achievement count in center
// - Display categories:
//   - Academic Competitions
//   - Technical Events
//   - Sports
//   - Internships
//   - Certifications
//   - Cultural Programs
// - Time period selector: This month, Last month, This year
// - Include legend with category names

// ### Recent Achievements Table
// - Filter dropdown: This week, This month, All
// - "See all" link to full achievements page
// - Table columns:
//   - Name (with avatar showing initials)
//   - Achievement ID
//   - Status (Verified, Pending, Rejected)
//   - Date
//   - Category
// - Show 5-10 most recent achievements

// ### Profile Completion Widget
// - Display overall portfolio completeness percentage
// - Show current achievements count
// - Show recommended count
// - Progress bar indicating completion percentage

// ### Achievement Highlights Widget
// - Display pinned/featured achievements
// - "Add highlight" button
// - Highlight preview showing:
//   - Achievement title
//   - Category badge
//   - Date of achievement
//   - Brief description

// ---

// ## Achievements Page

// ### Features
// - Full list of all achievements
// - Search by name, ID, or description
// - Filter by:
//   - Type (Academic / Extracurricular / Professional / All)
//   - Category
//   - Status (Verified / Pending / Rejected)
//   - Date range (custom date picker)
// - Sort by: Date, Category, Name
// - Pagination or infinite scroll

// ### Achievement List Display
// - Avatar with initials
// - Achievement title
// - Achievement ID
// - Category
// - Status badge
// - Date
// - Brief description

// ### Add Achievement
// - Button to add new achievement
// - Form fields:
//   - Type: Academic or Extracurricular
//   - Title
//   - Category (dropdown)
//   - Description
//   - Date (default to today)
//   - Supporting document/link (optional)
//   - Notes (optional)
// - Save and Cancel buttons

// ### Edit/Delete Achievement
// - Edit existing achievements
// - Delete with confirmation

// ---

// ## Categories Page

// ### My Categories Section
// - List all achievement categories
// - Add new category button
// - Each category displays:
//   - Category name
//   - Type (Academic / Extracurricular / Professional)
//   - Achievement count
// - Edit category details
// - Delete category with confirmation

// ### Add Category Form
// - Category name
// - Category type (Academic / Extracurricular / Professional)
// - Icon or color label
// - Description (optional)
// - Save and Cancel buttons

// ---

// ## Goals Page

// ### Achievement Goals
// - List of personal achievement goals
// - Add new goal button

// ### Goal Details
// - Goal name (e.g., "Win a Hackathon", "Complete 5 Certifications", "Represent College in Sports")
// - Target count or milestone
// - Current progress
// - Progress percentage
// - Target deadline
// - Linked achievements

// ### Add/Edit Goal Form
// - Goal name
// - Target milestone
// - Target date
// - Category association
// - Save and Cancel buttons

// ### Goal Actions
// - Update progress
// - Link achievement to goal
// - Edit goal
// - Delete goal
// - Mark as complete

// ---

// ## Analytics Page

// ### Achievement Trends
// - Line chart showing achievements logged over time
// - Time period selector: Weekly, Monthly, Yearly
// - Compare current period to previous period

// ### Category Breakdown
// - Bar chart or pie chart showing achievements by category
// - Rank categories by count
// - Show percentage of total for each category

// ### Academic vs Extracurricular
// - Side-by-side or stacked bar chart
// - Monthly comparison
// - Show net growth per month

// ### Top Achievements
// - List of highest impact/highlighted achievements
// - Filter by time period

// ---

// ## Reports Page

// ### Monthly Summary Report
// - Select month and year
// - Display:
//   - Total achievements added
//   - Top categories
//   - Goals completed
//   - Number of pending verifications

// ### Yearly Summary Report
// - Select year
// - Month-by-month breakdown
// - Annual totals
// - Year-over-year comparison

// ### Export Options
// - Export to CSV
// - Export to PDF
// - Select date range for export

// ---

// ## Data Model

// ### User
const UserSchema = {
  id: "string",
  name: "string",
  email: "string",
  avatar: "string | null",
  institution: "string",
  department: "string",
  profileCompleteness: "number",
  createdAt: "timestamp"
};

// ### Achievement
const AchievementSchema = {
  id: "string",
  title: "string",
  type: "academic | extracurricular | professional",
  category: "string",
  description: "string",
  status: "verified | pending | rejected",
  date: "timestamp",
  documentUrl: "string | null",
  notes: "string | null",
  isHighlighted: "boolean",
  createdAt: "timestamp"
};

// ### Category
const CategorySchema = {
  id: "string",
  name: "string",
  type: "academic | extracurricular | professional",
  icon: "string"
};

// ### Goal
const GoalSchema = {
  id: "string",
  name: "string",
  targetMilestone: "string",
  currentProgress: "number",
  targetDate: "timestamp",
  categoryId: "string",
  linkedAchievements: ["achievementId"],
  isCompleted: "boolean",
  createdAt: "timestamp"
};

// ### CategoryTarget
const CategoryTargetSchema = {
  id: "string",
  category: "string",
  targetCount: "number",
  achievedCount: "number",
  month: "string (YYYY-MM)"
};

// ---

// ## Default Categories

// ### Academic Categories
const academicCategories = [
  "Academic Competitions",
  "Technical Events",
  "Research & Projects",
  "Scholarships & Awards",
  "Certifications"
];

// ### Extracurricular Categories
const extracurricularCategories = [
  "Sports & Athletics",
  "Cultural Programs",
  "Volunteering & Social Work",
  "Leadership & Clubs"
];

// ### Professional Categories
const professionalCategories = [
  "Internships",
  "Workshops & Seminars",
  "Online Courses",
  "Publications"
];

// ---

// ## Core Functionalities

// ### Achievement Management
// - Create new achievements with full details
// - Edit existing achievements
// - Delete achievements
// - View achievement history with filters and search
// - Categorize achievements

// ### Portfolio Calculation
// - Automatically calculate total achievements from all records
// - Calculate monthly academic achievements
// - Calculate monthly extracurricular achievements
// - Calculate overall portfolio completeness
// - Calculate percentage changes month-over-month

// ### Category Tracking
// - Set category-wise achievement targets
// - Track achievements per category
// - Allocate goals to categories
// - Show remaining targets per category

// ### Category Management
// - Add achievement categories (display only, not graded)
// - Edit category details
// - Delete categories
// - Display category-wise achievement counts

// ### Goals Management
// - Create achievement goals
// - Track progress toward goals
// - Link achievements to goals
// - Edit and delete goals

// ### Analytics & Reporting
// - Generate achievement breakdowns by category
// - Show academic vs extracurricular trends
// - Provide monthly and yearly summaries
// - Export data to CSV or PDF

// ---

// ## Features for MVP
const mvpFeatures = [
  "Dashboard with key metrics (Total, Academic, Extracurricular, Certifications)",
  "Monthly achievement bar chart (Academic vs Extracurricular)",
  "Category distribution donut chart",
  "Recent achievements table",
  "Profile completion tracker",
  "Achievement highlights widget",
  "Add/edit/delete achievements",
  "Achievement history with filters",
  "Basic analytics charts",
  "Local data storage"
];

// ## Features to Exclude from MVP
const excludedFeatures = [
  "Institutional verification / official stamp",
  "Third-party certificate validation",
  "Multi-user / peer endorsements",
  "Notifications and reminders",
  "Document OCR / auto-fill from certificates",
  "Cloud sync and backup",
  "Social sharing / public portfolio link",
  "LinkedIn or resume builder integration"
];

// ---

// ## Technical Requirements

// ### Tech Stack
const techStack = {
  backend: "JSP, Servlets, JDBC",
  database: "MySQL",
  frontend: "Bootstrap (responsive UI)",
  authentication: "Secure register and login via Servlets"
};

// ### Data Storage
// - Persist all data in MySQL via JDBC
// - Data should survive session refresh
// - Structure data for potential future cloud migration

// ### Charts
// - Interactive charts with tooltips
// - Responsive sizing
// - Time period filtering

// ### Forms
// - Input validation on all forms
// - Error messages for invalid inputs
// - Confirmation dialogs for delete actions

// ### Performance
// - Fast load times
// - Smooth interactions
// - Handle 500+ achievement records without lag

// ---

// ## Summary

// Build a personal achievement tracker with the following core features: portfolio overview with key
// metrics, achievement and category charts, achievement management, profile completion tracker,
// highlights widget, goals tracking, and basic analytics. Focus on clean organization and intuitive
// functionality. All data stored in MySQL database via JDBC with JSP and Servlet-based backend.
