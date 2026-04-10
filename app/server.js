const express = require('express');
const rateLimit = require('express-rate-limit');
const { body, validationResult } = require('express-validator');
const xss = require('xss');

const app = express();
app.set('trust proxy', 1);
app.use(express.json());

const limiter = rateLimit({
  windowMs: 60 * 1000,
  max: 10,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    error: 'Too Many Requests',
    message: 'Has superado el límite de 10 peticiones por minuto.',
  },
});

const comentarioValidator = [
  body('puntuacion')
    .notEmpty().withMessage('La puntuación es requerida.')
    .isInt({ min: 1, max: 5 }).withMessage('La puntuación debe ser un entero entre 1 y 5.'),

  body('texto')
    .notEmpty().withMessage('El texto es requerido.')
    .isLength({ max: 200 }).withMessage('El texto no puede superar los 200 caracteres.')
    .customSanitizer((value) => {
      return xss(value, {
        whiteList: {},
        stripIgnoreTag: true,
        stripIgnoreTagBody: ['script', 'style'],
      });
    }),
];

app.post('/api/v1/comentarios', limiter, comentarioValidator, (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(422).json({
      error: 'Validación fallida',
      detalles: errors.array(),
    });
  }

  const { puntuacion, texto } = req.body;

  const comentario = {
    id: Date.now(),
    puntuacion: parseInt(puntuacion),
    texto,
    fecha: new Date().toISOString(),
  };

  return res.status(201).json({
    mensaje: 'Comentario recibido correctamente.',
    comentario,
  });
});

app.get('/health', (_req, res) => res.json({ status: 'ok' }));

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Servidor escuchando en puerto ${PORT}`));