const prisma = require('../config/database');

const createSiteVisit = async (req, res, next) => {
  try {
    const { title, projectId, planId } = req.body;
    const userId = req.user.id;

    if (!title || !projectId) {
      return res.status(400).json({ error: 'Title and projectId are required' });
    }

    const project = await prisma.project.findFirst({
      where: { id: projectId, userId }
    });

    if (!project) {
      return res.status(404).json({ error: 'Project not found' });
    }

    if (planId) {
      const plan = await prisma.plan.findFirst({
        where: { id: planId, projectId }
      });

      if (!plan) {
        return res.status(404).json({ error: 'Plan not found' });
      }
    }

    const siteVisit = await prisma.siteVisit.create({
      data: {
        title,
        projectId,
        planId
      },
      include: {
        project: {
          select: { id: true, name: true }
        },
        plan: {
          select: { id: true, name: true }
        }
      }
    });

    res.status(201).json(siteVisit);
  } catch (error) {
    next(error);
  }
};

const getSiteVisitsByProject = async (req, res, next) => {
  try {
    const { projectId } = req.params;
    const userId = req.user.id;

    const project = await prisma.project.findFirst({
      where: { id: projectId, userId }
    });

    if (!project) {
      return res.status(404).json({ error: 'Project not found' });
    }

    const siteVisits = await prisma.siteVisit.findMany({
      where: { projectId },
      include: {
        plan: true,
        pins: {
          include: {
            photos: true
          }
        }
      },
      orderBy: { createdAt: 'desc' }
    });

    res.status(200).json(siteVisits);
  } catch (error) {
    next(error);
  }
};

const getSiteVisitById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const siteVisit = await prisma.siteVisit.findUnique({
      where: { id },
      include: {
        project: true,
        plan: true,
        pins: {
          include: {
            photos: true
          }
        }
      }
    });

    if (!siteVisit) {
      return res.status(404).json({ error: 'Site visit not found' });
    }

    if (siteVisit.project.userId !== userId) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    res.status(200).json(siteVisit);
  } catch (error) {
    next(error);
  }
};

const deleteSiteVisit = async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const siteVisit = await prisma.siteVisit.findUnique({
      where: { id },
      include: { project: true }
    });

    if (!siteVisit) {
      return res.status(404).json({ error: 'Site visit not found' });
    }

    if (siteVisit.project.userId !== userId) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    await prisma.siteVisit.delete({ where: { id } });

    res.status(200).json({ message: 'Site visit deleted successfully' });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createSiteVisit,
  getSiteVisitsByProject,
  getSiteVisitById,
  deleteSiteVisit
};
