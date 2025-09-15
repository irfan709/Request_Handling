# 📌 Request Handling Workflow Prototype  

## 📖 Project Overview  
This project implements a **Request Handling Workflow System** with two roles:  

- **End User** → creates requests and tracks their status.  
- **Receiver** → reviews requests and confirms/rejects items.  

The system consists of:  
- **Backend** → Node.js + Express + MongoDB (REST APIs + Socket.IO for real-time updates).  
- **Frontend** → Flutter mobile app (Android/iOS) consuming the backend APIs.  

---

## 🚀 Features  
- **Authentication** with JWT (Register & Login).  
- **Role-based access** (`end user`, `receiver`).  

### End User can:  
- Register/Login  
- Create requests with multiple items  
- View their requests and statuses (`Pending`, `Confirmed`, `Partially Fulfilled`)  
- Track item-level statuses (`Available`, `Not Available`, `Reassigned`)  

### Receiver can:  
- Login as receiver  
- View pending requests  
- Review requests & update item statuses  
- Update overall request status  

### Real-time Communication
- ⚡ **Socket.IO integration** for instant notifications
- 🔔 Real-time alerts to receivers for new requests
- 📱 Live status updates for end users  

---

## 🛠️ Tech Stack

| Component | Technologies |
|-----------|-------------|
| **Backend** | Node.js, Express.js, MongoDB + Mongoose, JWT + bcrypt, Socket.IO |
| **Frontend** | Flutter, Provider/Bloc/Riverpod, HTTP package, Shared Preferences/Secure Storage |
| **Database** | MongoDB with Mongoose ODM |
| **Authentication** | JWT tokens with bcrypt encryption |
| **Real-time** | Socket.IO for live updates | 

---

## 📂 Folder Structure  

project-root/
├── backend/ # Node.js + Express server
│ ├── controllers/ # Route controllers
│ ├── models/ # MongoDB models
│ ├── routes/ # API routes
│ ├── middleware/ # Authentication middleware
│ └── server.js # Main server file
│
├── frontend/ # Flutter mobile application
│ ├── lib/
│ │ ├── screens/ # Flutter UI screens
│ │ ├── models/ # Dart data models
│ │ ├── services/ # API integration services
│ │ └── main.dart # Application entry point
│ └── pubspec.yaml # Flutter dependencies
│
└── README.md # Project documentation



---

## 📌 API Documentation  

### 🔑 Authentication Endpoints  

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| `POST` | `/auth/register` | Public | Register new user with role selection |
| `POST` | `/auth/login`    | Public | Authenticate user and receive JWT token |

---

### 👤 End User Endpoints  

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| `POST` | `/requests`     | End User | Create new request with items |
| `GET`  | `/requests`     | End User | Retrieve all user's requests |
| `GET`  | `/requests/:id` | End User | Get specific request details |

---

### 📦 Receiver Endpoints  

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| `GET`  | `/receiver/pending`     | Receiver | Fetch all pending requests |
| `GET`  | `/receiver/:id`         | Receiver | Get detailed request information |
| `PUT`  | `/receiver/:id/confirm` | Receiver | Update item statuses and confirm request |

---

## 📱 Mobile App Screens  

### End User Flow  
1. **Authentication** → Login/Register as End User  
2. **Dashboard** → View list of submitted requests with status indicators  
3. **New Request** → Create request with multiple items  
4. **Request Details** → Monitor detailed status of each item  

### Receiver Flow  
1. **Login** → Authenticate as Receiver role  
2. **Pending Requests** → Browse all pending requests from users  
3. **Request Review** → Update item statuses and add notes  
4. **Confirmation** → Finalize request processing  

---

## 🔔 Real-Time Events  

| Event | Direction | Trigger | Description |
|-------|-----------|---------|-------------|
| `newRequest`    | → Receivers | End User creates request | Notifies all receivers of new pending request |
| `requestUpdate` | → End User | Receiver updates request | Informs user of status changes to their request |

---

## 🚦 Getting Started  

### Prerequisites  
- **Node.js** (v16+ recommended)  
- **MongoDB** (local instance or MongoDB Atlas)  
- **Flutter SDK** (latest stable)  
- **Android Studio / Xcode** (for running on emulator/device)  

---

### 🔧 Installation  

```bash
# Navigate to backend folder
cd backend

# Install dependencies
npm install


# Navigate to frontend folder
cd frontend

# Install dependencies
flutter pub get

