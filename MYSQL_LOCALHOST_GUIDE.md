# ALYN SHIR Platform - Localhost & MySQL Setup Guide (VS Code)

This comprehensive guide will walk you step-by-step from downloading this repository from Google AI Studio to running the full system locally on your computer with a **MySQL database** using **Visual Studio Code (VS Code)**.

---

## 📋 Prerequisites

Before starting, ensure you have the following installed on your machine:
1. **Node.js (v18, v20, or higher)**: Download from [https://nodejs.org/](https://nodejs.org/) (Choose the LTS version).
2. **Visual Studio Code**: Download from [https://code.visualstudio.com/](https://code.visualstudio.com/).
3. **MySQL Server**: You can use any of the following:
   - **XAMPP** (Easiest for Windows/Mac): [https://www.apachefriends.org/](https://www.apachefriends.org/) (Includes Apache, MySQL, and phpMyAdmin).
   - **WampServer** / **Laragon** (Windows alternatives).
   - **MySQL Community Server + MySQL Workbench**: [https://dev.mysql.com/downloads/](https://dev.mysql.com/downloads/).
   - **Docker** (`docker run -d -p 3306:3306 --name mysql -e MYSQL_ROOT_PASSWORD= mysql:8`).

---

## 🚀 Step 1: Download the Project from Google AI Studio

1. In the top-right corner of Google AI Studio, click on the **Settings** or **Export / Download** icon (or three dots `...`).
2. Select **Export to ZIP** or **Download Code**.
3. Save the ZIP file to your computer (e.g., `Downloads` or `Documents`).
4. Right-click the downloaded ZIP file and select **Extract All...** (or extract using 7-Zip / Unzip).

---

## 📂 Step 2: Open the Project in VS Code

1. Open **Visual Studio Code**.
2. Go to **File** > **Open Folder...** (or press `Ctrl+K Ctrl+O` on Windows, `Cmd+O` on Mac).
3. Select the extracted project folder (`alyn-shir-platform` or the folder containing `package.json`).
4. Click **Select Folder**.
5. Open the built-in terminal in VS Code by pressing **`Ctrl + \``** (backtick) or going to **Terminal** > **New Terminal**.

---

## 🗄️ Step 3: Setup the MySQL Database

### Option A: Using XAMPP / phpMyAdmin (Recommended)
1. Open the **XAMPP Control Panel**.
2. Click **Start** next to **MySQL** (and **Apache** if you want phpMyAdmin).
3. Open your browser and go to: `http://localhost/phpmyadmin`
4. Click on **Import** in the top navigation bar.
5. Under **File to import**, click **Choose File**.
6. Navigate to your project directory and choose:
   ```
   database/schema.sql
   ```
7. Scroll to the bottom and click **Import** (or **Go**).
8. The script will automatically:
   - Create the database `alynshir_maritime`.
   - Create all tables: `staff_accounts`, `vessels`, `tour_packages`, `bookings`, `passengers`, `otp_dispatches`, `payments`, and `audit_logs`.
   - Seed default expedition packages, Philippine fleet vessels, staff accounts, and sample charters!

### Option B: Using MySQL Command Line (CLI)
Open your terminal or Command Prompt and run:
```bash
mysql -u root -p < database/schema.sql
```
*(If your root user has no password, simply press Enter when prompted).*

---

## ⚙️ Step 4: Configure the Environment File (`.env`)

In VS Code's file explorer on the left:
1. Create a new file in the root directory named **`.env`** (alongside `package.json`).
2. Copy the contents from `.env.example` into your new `.env` file:

```env
# Server Port
PORT=3000

# MySQL Database Configuration
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=alynshir_maritime
DB_USERNAME=root
DB_PASSWORD=

# Gemini AI Key (Optional - for Philippine Archipelago Concierge)
GEMINI_API_KEY=

# EmailJS Service for Email OTP Dispatch (Optional - can use Database OTP fallback)
VITE_EMAILJS_SERVICE_ID=service_fvtrijl
VITE_EMAILJS_TEMPLATE_ID=template_k2rr6sa
VITE_EMAILJS_PUBLIC_KEY=lFvRN2wduy5HDdxII
```

> **Note on Passwords**:
> - If you are using standard **XAMPP**, `DB_USERNAME=root` and `DB_PASSWORD=` (leave password blank).
> - If you set a root password during MySQL installation (e.g. `root` or `admin`), enter it in `DB_PASSWORD=your_password`.

---

## 📦 Step 5: Install Project Dependencies

In the VS Code terminal, run:
```bash
npm install
```
This will install all required npm packages including Express, React, Vite, Tailwind CSS, Lucide icons, and `mysql2`.

---

## ▶️ Step 6: Start the Local Development Server

In the VS Code terminal, run:
```bash
npm run dev
```

You will see output similar to:
```
Server running on http://0.0.0.0:3000
Vite dev server ready
```

---

## 🌐 Step 7: Open in Your Web Browser

Open your browser (Chrome, Edge, Brave, Firefox) and navigate to:
```
http://localhost:3000
```

The ALYN SHIR Marine Expeditions platform is now running live on your localhost powered by your local MySQL database!

---

## 🔑 Default Accounts & Credentials

### Administrative Officers:
| Role | Officer Name | Email | Default Password |
| :--- | :--- | :--- | :--- |
| **Super Admin** | John Raymart Dordines | `johnraymartdordines@gmail.com` | `Password123!` |
| **Operations Manager** | Prince Erl Benavidez | `princebenavidez@gmail.com` | `Password123!` |
| **Finance Officer** | Brian Jake B. Tallada | `briantallada23@gmail.com` | `Password123!` |
| **Tour Guide** | Babyjane G. Latonio | `babyjanelatonio@gmail.com` | `Password123!` |

- **Master Passkey**: `ALYN-2026`

### 🛡️ What if Email / SMTP Fails During OTP Login?
When requesting an OTP in the Admin Portal:
1. Enter the officer password (`Password123!`).
2. If SMTP or EmailJS delivery is blocked or slow, click the small button:
   **`[Show OTP from Database ▾]`**
3. It toggles a dropdown showing the active 6-digit OTP code directly queried from the `otp_dispatches` MySQL table.
4. Click **Auto-Fill** to automatically insert and authenticate in one click!

---

## 🛠️ Useful MySQL Queries for Testing

You can inspect and query your database anytime via phpMyAdmin or MySQL CLI:

- View active OTP codes generated:
  ```sql
  SELECT * FROM alynshir_maritime.otp_dispatches ORDER BY id DESC LIMIT 10;
  ```
- View bookings and client manifests:
  ```sql
  SELECT id, lead_guest_name, destination, status, embarkation_status FROM alynshir_maritime.bookings;
  ```
- View passenger manifest roster:
  ```sql
  SELECT booking_id, full_name, age, nationality, id_verified, checked_in, checked_out FROM alynshir_maritime.passengers;
  ```

---

## ❓ Troubleshooting

1. **`ECONNREFUSED 127.0.0.1:3306`**:
   - Ensure the MySQL service is started in XAMPP / MySQL Service Manager.
   - Check that MySQL is listening on port 3306.

2. **`Access denied for user 'root'@'localhost'`**:
   - Check your password in `.env` (`DB_PASSWORD`). By default in XAMPP, it is empty (`DB_PASSWORD=`).

3. **Port 3000 is already in use**:
   - If port 3000 is occupied by another application, you can run `npx kill-port 3000` or change `PORT=3001` in your `.env`.
