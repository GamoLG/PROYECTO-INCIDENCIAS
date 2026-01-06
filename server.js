require('dotenv').config();
const express = require('express');
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const User = require('./models/User');

const app = express();
const PORT = process.env.PORT || 5000;
const MONGODB_URI = process.env.MONGODB_URI;

// Middleware para parsear JSON
app.use(express.json());

// Conexión a MongoDB
mongoose.connect(MONGODB_URI, {
    useNewUrlParser: true,
    useUnifiedTopology: true
})
.then(async () => {
    console.log('Conectado a MongoDB');

    // Crear usuario administrador por defecto si no existe
    try {
        let adminUser = await User.findOne({ rol: 'admin' });
        if (!adminUser) {
            const salt = await bcrypt.genSalt(10);
            const hashedPassword = await bcrypt.hash('admin123', salt);

            adminUser = new User({
                dni: 'ADMIN001',
                nombreCompleto: 'Administrador Municipal',
                correoElectronico: 'admin@gmail.com',
                password: hashedPassword,
                rol: 'admin',
                cargo: 'Director de Gestión Urbana'
            });
            await adminUser.save();
            console.log('Usuario administrador por defecto creado.');
        }
    } catch (error) {
        console.error('Error al crear el usuario administrador por defecto:', error);
    }
})
.catch(err => console.error('Error de conexión a MongoDB:', err));

// Ruta de prueba
app.get('/', (req, res) => {
    res.send('API de Reporte Ciudadano Cusco funcionando!');
});

// Usar rutas de autenticación
app.use('/api/auth', require('./routes/auth'));

app.listen(PORT, () => {
    console.log(`Servidor corriendo en el puerto ${PORT}`);
});
