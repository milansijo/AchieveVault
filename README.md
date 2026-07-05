# AchieveVault 🏆

**AchieveVault** is a robust, role-based academic and extracurricular achievement tracking platform designed for educational institutions. Built with Java Servlets and JSP, it streamlines the process of students logging their milestones, teachers reviewing them, and academic administrators assigning dynamic activity points.

## 🚀 Key Features

- **4-Tier Role-Based Access Control (RBAC)**: Secure routing and dedicated dashboards for Students, Teachers, Academic Admins, and Super Admins.
- **Dynamic Point Engine**: Super Admins can configure custom point-matrices per student group and achievement category.
- **Multi-Step Approval Workflow**: Achievements follow a strict state-machine flow (`Pending` -> `Forwarded` -> `Approved` or `Rejected`).
- **Military-Grade File Uploads**: Student certificates are encrypted on the disk using a custom `FileEncryptionUtil` and stored outside the web root for maximum security.
- **Advanced Security**: Global CSRF filter intercepts all state-changing requests, and passwords are comprehensively hashed and salted.
- **Transactional Emails**: Automated password recovery emails powered by the Brevo SMTP API.
- **Rich Analytics**: Built-in data visualization using Chart.js for students to track their progress against custom goals.

## 🛠️ Technology Stack

| Component | Technology |
|---|---|
| **Backend** | Java Servlets (Jakarta EE) |
| **Frontend** | JSP, HTML5, CSS3, Vanilla JavaScript, Bootstrap 5 |
| **Database** | MySQL 8.0 |
| **Server** | Apache Tomcat 11 |
| **Integrations** | Brevo Transactional Email API |

## 🏗️ Local Development Setup

### Prerequisites
- Java JDK 17+
- Apache Tomcat 11
- MySQL 8.0+

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/milansijo/AchieveVault.git
   cd AchieveVault
   ```

2. **Database Setup:**
   Create a new MySQL database named `jm_achievement_tracker` and import the schema:
   ```bash
   mysql -u root -p -e "CREATE DATABASE jm_achievement_tracker;"
   mysql -u root -p jm_achievement_tracker < sql/schema.sql
   ```

3. **Environment Variables:**
   Set the following environment variables on your machine:
   - `DB_USER` (MySQL Username)
   - `DB_PASSWORD` (MySQL Password)
   - `BREVO_API_KEY` (Optional: for password reset emails)
   *(Note: If DB variables are not set, the app will gracefully default to root/root for local testing).*

4. **Deploy to Tomcat:**
   Run the included deployment script to compile the Java files and copy the web resources into your Tomcat directory:
   ```cmd
   .\deploy.bat
   ```

5. **Access the App:**
   Open your browser and navigate to: `http://localhost:8080/AchievementTracker`

## ☁️ AWS Elastic Beanstalk Deployment

This project is configured for easy deployment to AWS Elastic Beanstalk.

1. Run the custom build script:
   ```cmd
   .\build_war.bat
   ```
2. A `ROOT.war` file will be generated in your project directory.
3. Upload `ROOT.war` directly to your AWS Elastic Beanstalk environment.
4. Set the `DB_URL`, `DB_USER`, and `DB_PASSWORD` environment variables in the AWS Configuration Console to point to your Amazon RDS instance.

## 🔒 Security Posture

- **SQL Injection Prevention:** 100% adherence to `PreparedStatement` across all DAOs.
- **Session Hijacking / CSRF:** Global `CsrfFilter` validates secure tokens on all `POST` requests.
- **Access Control:** `AuthUtils` enforces strict backend session-guarding on every protected route.

---
*Developed by Milan Sijo*
