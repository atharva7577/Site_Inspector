const prisma = require('../config/database');

const uploadPlan = async (req, res, next) => {
  try {
    const { name, projectId } = req.body;
    const userId = req.user.id;

    if (!name || !projectId) {
      return res.status(400).json({ error: 'Name and projectId are required' });
    }

    if (!req.file) {
      return res.status(400).json({ error: 'Plan image is required' });
    }

    const project = await prisma.project.findFirst({
      where: { id: projectId, userId }
    });

    if (!project) {
      return res.status(404).json({ error: 'Project not found' });
    }

    const imageUrl = `/uploads/${req.file.filename}`;

    const plan = await prisma.plan.create({
      data: {
        name,
        imageUrl,
        projectId
      },
      include: {
        project: {
          select: { id: true, name: true }
        }
      }
    });

    res.status(201).json(plan);
  } catch (error) {
    next(error);
  }
};

const getPlansByProject = async (req, res, next) => {
  try {
    const { projectId } = req.params;
    const userId = req.user.id;

    const project = await prisma.project.findFirst({
      where: { id: projectId, userId }
    });

    if (!project) {
      return res.status(404).json({ error: 'Project not found' });
    }

    const plans = await prisma.plan.findMany({
      where: { projectId },
      orderBy: { id: 'asc' }
    });

    res.status(200).json(plans);
  } catch (error) {
    next(error);
  }
};

const deletePlan = async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const plan = await prisma.plan.findUnique({
      where: { id },
      include: { project: true }
    });

    if (!plan) {
      return res.status(404).json({ error: 'Plan not found' });
    }

    if (plan.project.userId !== userId) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    await prisma.plan.delete({ where: { id } });

    res.status(200).json({ message: 'Plan deleted successfully' });
  } catch (error) {
    next(error);
  }
};

module.exports = { uploadPlan, getPlansByProject, deletePlan };
