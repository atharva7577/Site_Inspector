const prisma = require('../config/database');

const createPin = async (req, res, next) => {
  try {
    const {
      x,
      y,
      angle,
      title,
      trade,
      observationType,
      status,
      assignedTo,
      notes,
      siteVisitId
    } = req.body;
    const userId = req.user.id;

    if (!x || !y || !title || !trade || !observationType || !siteVisitId) {
      return res.status(400).json({
        error: 'x, y, title, trade, observationType, and siteVisitId are required'
      });
    }

    const siteVisit = await prisma.siteVisit.findUnique({
      where: { id: siteVisitId },
      include: { project: true }
    });

    if (!siteVisit) {
      return res.status(404).json({ error: 'Site visit not found' });
    }

    if (siteVisit.project.userId !== userId) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    const pin = await prisma.pin.create({
      data: {
        x: parseFloat(x),
        y: parseFloat(y),
        angle: angle ? parseFloat(angle) : 0,
        title,
        trade,
        observationType,
        status: status || 'Open',
        assignedTo,
        notes,
        siteVisitId
      }
    });

    res.status(201).json(pin);
  } catch (error) {
    next(error);
  }
};

const getPinsBySiteVisit = async (req, res, next) => {
  try {
    const { siteVisitId } = req.params;
    const userId = req.user.id;

    const siteVisit = await prisma.siteVisit.findUnique({
      where: { id: siteVisitId },
      include: { project: true }
    });

    if (!siteVisit) {
      return res.status(404).json({ error: 'Site visit not found' });
    }

    if (siteVisit.project.userId !== userId) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    const pins = await prisma.pin.findMany({
      where: { siteVisitId },
      include: {
        photos: true
      }
    });

    res.status(200).json(pins);
  } catch (error) {
    next(error);
  }
};

const updatePin = async (req, res, next) => {
  try {
    const { id } = req.params;
    const updateData = req.body;
    const userId = req.user.id;

    const pin = await prisma.pin.findUnique({
      where: { id },
      include: {
        siteVisit: {
          include: { project: true }
        }
      }
    });

    if (!pin) {
      return res.status(404).json({ error: 'Pin not found' });
    }

    if (pin.siteVisit.project.userId !== userId) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    const updatedPin = await prisma.pin.update({
      where: { id },
      data: updateData,
      include: {
        photos: true
      }
    });

    res.status(200).json(updatedPin);
  } catch (error) {
    next(error);
  }
};

const deletePin = async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const pin = await prisma.pin.findUnique({
      where: { id },
      include: {
        siteVisit: {
          include: { project: true }
        }
      }
    });

    if (!pin) {
      return res.status(404).json({ error: 'Pin not found' });
    }

    if (pin.siteVisit.project.userId !== userId) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    await prisma.pin.delete({ where: { id } });

    res.status(200).json({ message: 'Pin deleted successfully' });
  } catch (error) {
    next(error);
  }
};

const addPinPhoto = async (req, res, next) => {
  try {
    const { pinId } = req.body;
    const userId = req.user.id;

    if (!pinId) {
      return res.status(400).json({ error: 'pinId is required' });
    }

    if (!req.file) {
      return res.status(400).json({ error: 'Photo is required' });
    }

    const pin = await prisma.pin.findUnique({
      where: { id: pinId },
      include: {
        siteVisit: {
          include: { project: true }
        }
      }
    });

    if (!pin) {
      return res.status(404).json({ error: 'Pin not found' });
    }

    if (pin.siteVisit.project.userId !== userId) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    const imageUrl = `/uploads/${req.file.filename}`;

    const pinPhoto = await prisma.pinPhoto.create({
      data: {
        imageUrl,
        pinId
      }
    });

    res.status(201).json(pinPhoto);
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createPin,
  getPinsBySiteVisit,
  updatePin,
  deletePin,
  addPinPhoto
};
