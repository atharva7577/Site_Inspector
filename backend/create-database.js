const { exec } = require('child_process');
const util = require('util');
const execPromise = util.promisify(exec);

async function createDatabase() {
  try {
    console.log('🔄 Creating database if it doesn\'t exist...');
    
    // Use Prisma db push to create database and schema
    const { stdout, stderr } = await execPromise('npx prisma db push --accept-data-loss', {
      cwd: __dirname
    });
    
    if (stdout) console.log(stdout);
    if (stderr) console.error(stderr);
    
    console.log('✅ Database and schema setup complete!');
  } catch (error) {
    console.error('❌ Error:', error.message);
    throw error;
  }
}

createDatabase()
  .then(() => {
    console.log('\n🎉 Database setup complete!');
    process.exit(0);
  })
  .catch((err) => {
    console.error('\n❌ Database setup failed:', err.message);
    process.exit(1);
  });

