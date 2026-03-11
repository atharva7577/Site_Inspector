# Site Inspector Backend

Production-ready backend for construction site inspection application.

## Tech Stack

- Node.js
- Express.js
- PostgreSQL
- Prisma ORM
- JWT Authentication
- Multer (File Uploads)
- bcrypt (Password Hashing)
- CORS & Helmet (Security)
- Morgan (Logging)

## Setup Instructions

### 1. Install Dependencies

```bash
npm install
```

### 2. Environment Configuration

Create a `.env` file in the root directory:

```env
PORT=5000
DATABASE_URL=postgresql://username:password@localhost:5432/site_inspector?schema=public
JWT_SECRET=your_super_secret_jwt_key_change_this_in_production
```

### 3. Database Setup

```bash
# Generate Prisma Client
npm run prisma:generate

# Run migrations
npm run prisma:migrate

# (Optional) Open Prisma Studio
npm run prisma:studio
```

### 4. Start Server

```bash
# Development mode
npm run dev

# Production mode
npm start
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user

### Projects (Protected)
- `POST /api/projects` - Create project
- `GET /api/projects` - Get all user projects
- `GET /api/projects/:id` - Get project by ID
- `PUT /api/projects/:id` - Update project
- `DELETE /api/projects/:id` - Delete project

### Plans (Protected)
- `POST /api/plans` - Upload plan (multipart/form-data)
- `GET /api/plans/project/:projectId` - Get plans by project
- `DELETE /api/plans/:id` - Delete plan

### Site Visits (Protected)
- `POST /api/sitevisits` - Create site visit
- `GET /api/sitevisits/project/:projectId` - Get site visits by project
- `GET /api/sitevisits/:id` - Get site visit by ID
- `DELETE /api/sitevisits/:id` - Delete site visit

### Pins (Protected)
- `POST /api/pins` - Create pin
- `GET /api/pins/sitevisit/:siteVisitId` - Get pins by site visit
- `PUT /api/pins/:id` - Update pin
- `DELETE /api/pins/:id` - Delete pin
- `POST /api/pins/photo` - Add photo to pin (multipart/form-data)

### Reports (Protected)
- `GET /api/reports/generate/:siteVisitId` - Generate report (placeholder)

## Database Schema

### User
- id, name, email, password, role, companyName, companyLogo, createdAt

### Project
- id, name, address, imageUrl, userId, createdAt

### Plan
- id, name, imageUrl, projectId

### SiteVisit
- id, title, createdAt, projectId, planId

### Pin
- id, x, y, angle, title, trade, observationType, status, assignedTo, notes, siteVisitId

### PinPhoto
- id, imageUrl, pinId

## Authentication

All protected routes require JWT token in Authorization header:

```
Authorization: Bearer <token>
```

## File Uploads

Supported file types: JPEG, JPG, PNG, GIF, PDF
Maximum file size: 10MB
Upload directory: `/uploads`

## Error Handling

All errors return JSON response with error message and appropriate status code.

## Security Features

- Helmet.js for security headers
- CORS enabled
- Password hashing with bcrypt
- JWT token authentication
- File type validation
- Authorization checks on all protected routes
