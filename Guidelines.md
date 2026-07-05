// # JM Solutionss Brand Guidelines

// ## Brand Name
// **JM Solutionss**
// Always written with two "s" at the end. Never written as "JM Solutions" (single s).
// Applied across all pages of the Personal Achievement Tracker — JSP/Servlet project.

// ### Acceptable Usage
// - JM Solutionss
// - JM SOLUTIONSS (all caps)

// ### Unacceptable Usage
// - JM Solutions (single s)
// - Jm Solutionss (lowercase)
// - jm solutionss (all lowercase)
// - JMSolutionss (no space)

// ---

// ## Logo Usage

// ### Clear Space
// Maintain clear space around the logo equal to the height of the "J" in the logo on all sides.
// Apply this rule in the JSP header, login page, and registration page.

// ### Minimum Size
// - Digital: 120px width minimum
// - Print: 1 inch / 25mm width minimum

// ### Logo Don'ts
// - Do not stretch or distort the logo
// - Do not rotate the logo
// - Do not change the logo colors outside of approved variations
// - Do not add effects (shadows, gradients, outlines)
// - Do not place the logo on busy backgrounds

// ---

// ## Color Palette

// ### Primary Color
// **JM Dark Blue**
// Use as: Primary brand color, headers, buttons, key UI elements, logo
// Applied in JSP: Navigation bar, primary buttons, dashboard card headers, table headers
const colorPrimary = {
  name: "JM Dark Blue",
  HEX: "#2E3A8C",
  RGB: "46, 58, 140",
  CMYK: "87, 79, 0, 20",
  HSL: "232°, 51%, 36%"
};

// ### Secondary Colors
// **JM Light Blue**
// Use as: Accents, hover states, secondary buttons, highlights
// Applied in JSP: Hover effects on nav links, badge highlights, chart accent color
const colorSecondary = {
  name: "JM Light Blue",
  HEX: "#4A5FD9",
  RGB: "74, 95, 217"
};

// **JM Navy**
// Use as: Dark backgrounds, footer, text on light backgrounds
// Applied in JSP: Footer section, sidebar (if used), dark mode backgrounds
const colorNavy = {
  name: "JM Navy",
  HEX: "#1A2254",
  RGB: "26, 34, 84"
};

// ### Neutral Colors
// **White**
// Use as: Backgrounds, text on dark backgrounds, cards
// Applied in JSP: Card backgrounds, modal backgrounds, form input backgrounds
const colorWhite = {
  name: "White",
  HEX: "#FFFFFF"
};

// **Light Gray**
// Use as: Page backgrounds, subtle dividers
// Applied in JSP: Main page background, table row dividers, input borders
const colorLightGray = {
  name: "Light Gray",
  HEX: "#F5F7FA"
};

// **Dark Gray**
// Use as: Body text, secondary text
// Applied in JSP: Achievement descriptions, table cell text, form labels
const colorDarkGray = {
  name: "Dark Gray",
  HEX: "#4A4A4A"
};

// **Black**
// Use as: Headings, primary text
// Applied in JSP: Page titles, section headings, achievement titles
const colorBlack = {
  name: "Black",
  HEX: "#1A1A1A"
};

// ---

// ## Typography

// ### Primary Font
// **Inter** (or SF Pro, Helvetica Neue as fallbacks)
// Import via Google Fonts in JSP head: <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&display=swap" rel="stylesheet">

// ### Font Weights
// - **Bold (700)**: Headings, emphasis
// - **Semi-Bold (600)**: Subheadings, labels
// - **Regular (400)**: Body text, paragraphs
// - **Light (300)**: Captions, secondary text (use sparingly)

// ### Font Sizes
// Applied in Bootstrap utility classes or custom CSS in JSP stylesheets
const fontSizes = {
  H1: "32px / 2rem",
  H2: "24px / 1.5rem",
  H3: "20px / 1.25rem",
  Body: "16px / 1rem",
  Small: "14px / 0.875rem",
  Caption: "12px / 0.75rem"
};

// ### Line Height
const lineHeight = {
  Headings: 1.2,
  Body: 1.5
};

// ---

// ## UI Elements

// ### Buttons
// Applied in JSP using Bootstrap btn classes with custom overrides

// **Primary Button**
// Used for: Save Achievement, Submit Form, Login, Register
const primaryButton = {
  background: "#2E3A8C",
  text: "#FFFFFF",
  borderRadius: "8px",
  hover: "#4A5FD9"
};

// **Secondary Button**
// Used for: Cancel, Back, Edit
const secondaryButton = {
  background: "transparent",
  border: "2px solid #2E3A8C",
  text: "#2E3A8C",
  hover: "Light blue background tint"
};

// ### Cards
// Applied in JSP dashboard metric cards, achievement list cards, highlights widget
const cardStyle = {
  background: "#FFFFFF",
  borderRadius: "12px",
  shadow: "0 2px 8px rgba(0, 0, 0, 0.08)"
};

// ### Input Fields
// Applied in JSP add/edit achievement forms, login form, registration form
const inputStyle = {
  border: "1px solid #E0E0E0",
  borderRadius: "8px",
  focusBorder: "#2E3A8C"
};

// ---

// ## Iconography
// - Style: Outlined or filled, consistent stroke width
// - Size: 24px standard, 20px small, 32px large
// - Color: Match text color or JM Dark Blue (#2E3A8C) for emphasis
// - Recommended library for JSP project: Bootstrap Icons or Font Awesome (CDN import in JSP head)

// ### Icon Usage in JSP Pages
// - Dashboard metrics: use category icons (trophy, certificate, sports, star)
// - Navigation tabs: use matching icons per section (home, list, tag, target, bar-chart, file)
// - Action buttons: use icons alongside text (plus for add, pencil for edit, trash for delete)

// ---

// ## Tone of Voice
// - **Professional**: Clear, trustworthy, knowledgeable
// - **Approachable**: Friendly, helpful, not overly formal
// - **Concise**: Direct, no jargon, easy to understand

// ### Application in JSP Project
// - Form validation messages: clear and friendly (e.g., "Please enter an achievement title")
// - Empty state messages: encouraging (e.g., "No achievements yet — start by adding one!")
// - Success messages: positive and brief (e.g., "Achievement saved successfully!")
// - Delete confirmations: direct (e.g., "Are you sure you want to delete this achievement?")

// ---

// ## Bootstrap Integration (JSP Specific)
// All UI elements should follow JM Solutionss brand colors via Bootstrap overrides in a custom CSS file

// ### Recommended Bootstrap CDN for JSP Head
// <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
// <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

// ### Custom CSS Overrides
const bootstrapOverrides = {
  ".btn-primary": { backgroundColor: "#2E3A8C", borderColor: "#2E3A8C" },
  ".btn-primary:hover": { backgroundColor: "#4A5FD9", borderColor: "#4A5FD9" },
  ".navbar": { backgroundColor: "#2E3A8C" },
  ".card": { borderRadius: "12px", boxShadow: "0 2px 8px rgba(0,0,0,0.08)" },
  "body": { fontFamily: "'Inter', sans-serif", backgroundColor: "#F5F7FA", color: "#1A1A1A" }
};

// ---

// ## Contact
// For brand-related questions or asset requests, contact the JM Solutionss brand team.
