const bcrypt = require('bcrypt');
const prisma = require('./src/config/database');

async function createTestUser() {
  try {
    const testUserId = '00000000-0000-0000-0000-000000000001';
    
    // Check if user already exists
    const existingUser = await prisma.user.findUnique({
      where: { id: testUserId }
    });

    if (existingUser) {
      console.log('✅ Test user already exists');
      console.log('User ID:', existingUser.id);
      console.log('Email:', existingUser.email);
      return;
    }

    // Create test user
    const hashedPassword = await bcrypt.hash('test123', 10);
    
    const user = await prisma.user.create({
      data: {
        id: testUserId,
        name: 'Test User',
        email: 'test@example.com',
        password: hashedPassword,
        role: 'user',
        companyName: 'Test Company'
      }
    });

    console.log('✅ Test user created successfully!');
    console.log('User ID:', user.id);
    console.log('Email:', user.email);
    console.log('Password: test123');
  } catch (error) {
    console.error('❌ Error creating test user:', error.message);
  } finally {
    await prisma.$disconnect();
  }
}

createTestUser();
