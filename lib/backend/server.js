const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const path = require('path');

const app = express();
app.use(cors());
app.use(express.json());
app.use('/uploads', express.static('uploads'));

// Multer configuration for file uploads
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, 'uploads/');
  },
  filename: (req, file, cb) => {
    cb(null, Date.now() + path.extname(file.originalname));
  }
});
const upload = multer({ storage: storage });

// MongoDB Connection
mongoose.connect('mongodb://localhost:27017/jobsearch', {
  useNewUrlParser: true,
  useUnifiedTopology: true,
}).then(() => console.log('MongoDB connected successfully'))
  .catch(err => console.log('MongoDB connection error:', err));

// Database Schemas
const UserSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  name: { type: String, required: true },
  profileImage: String,
  resumeUrl: String,
  userType: { type: String, enum: ['job_seeker', 'employer'], default: 'job_seeker' },
  savedJobs: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Job' }],
  createdAt: { type: Date, default: Date.now }
});

const JobSchema = new mongoose.Schema({
  title: { type: String, required: true },
  companyName: { type: String, required: true },
  companyLogo: String,
  description: { type: String, required: true },
  location: { type: String, required: true },
  category: { type: String, required: true },
  experienceLevel: { type: String, required: true },
  requirements: [String],
  skills: [String],
  salaryMin: Number,
  salaryMax: Number,
  employmentType: { type: String, enum: ['full-time', 'part-time', 'contract', 'remote'] },
  benefits: [String],
  employerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  postedDate: { type: Date, default: Date.now },
  deadline: Date,
  isActive: { type: Boolean, default: true },
  applicantsCount: { type: Number, default: 0 },
  tags: [String]
});

const ApplicationSchema = new mongoose.Schema({
  jobId: { type: mongoose.Schema.Types.ObjectId, ref: 'Job', required: true },
  userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  status: { type: String, enum: ['pending', 'review', 'interview', 'accepted', 'rejected'], default: 'pending' },
  appliedDate: { type: Date, default: Date.now },
  resumeUrl: String,
  coverLetter: String
});

const MessageSchema = new mongoose.Schema({
  senderId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  receiverId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  message: { type: String, required: true },
  isRead: { type: Boolean, default: false },
  createdAt: { type: Date, default: Date.now }
});

const User = mongoose.model('User', UserSchema);
const Job = mongoose.model('Job', JobSchema);
const Application = mongoose.model('Application', ApplicationSchema);
const Message = mongoose.model('Message', MessageSchema);

// Middleware for authentication
const authenticate = async (req, res, next) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];
    if (!token) throw new Error('No token provided');
    const decoded = jwt.verify(token, 'secret_key');
    req.userId = decoded.userId;
    next();
  } catch (error) {
    res.status(401).json({ error: 'Authentication failed' });
  }
};

// ==================== AUTH ENDPOINTS ====================

app.post('/api/auth/register', async (req, res) => {
  try {
    const { email, password, name } = req.body;
    const existingUser = await User.findOne({ email });
    if (existingUser) throw new Error('User already exists');

    const hashedPassword = await bcrypt.hash(password, 10);
    const user = new User({ email, password: hashedPassword, name });
    await user.save();

    const token = jwt.sign({ userId: user._id }, 'secret_key', { expiresIn: '7d' });
    res.json({ token, user: { id: user._id, email, name, userType: user.userType } });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const user = await User.findOne({ email });
    if (!user) throw new Error('User not found');

    const isValid = await bcrypt.compare(password, user.password);
    if (!isValid) throw new Error('Invalid password');

    const token = jwt.sign({ userId: user._id }, 'secret_key', { expiresIn: '7d' });
    res.json({ token, user: { id: user._id, email: user.email, name: user.name, userType: user.userType } });
  } catch (error) {
    res.status(401).json({ error: error.message });
  }
});

// ==================== JOB ENDPOINTS ====================

app.get('/api/jobs', async (req, res) => {
  try {
    const { category, location, minSalary, maxSalary, experience, search, page = 1, limit = 20 } = req.query;
    let query = { isActive: true };

    if (category && category !== 'All') query.category = category;
    if (location) query.location = { $regex: location, $options: 'i' };
    if (minSalary) query.salaryMin = { $gte: parseInt(minSalary) };
    if (maxSalary) query.salaryMax = { $lte: parseInt(maxSalary) };
    if (experience && experience !== 'All') query.experienceLevel = experience;
    if (search) {
      query.$or = [
        { title: { $regex: search, $options: 'i' } },
        { companyName: { $regex: search, $options: 'i' } },
        { skills: { $in: [new RegExp(search, 'i')] } }
      ];
    }

    const skip = (parseInt(page) - 1) * parseInt(limit);
    const jobs = await Job.find(query)
      .sort({ postedDate: -1 })
      .skip(skip)
      .limit(parseInt(limit));

    const total = await Job.countDocuments(query);

    res.json({
      jobs,
      total,
      page: parseInt(page),
      totalPages: Math.ceil(total / parseInt(limit))
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/jobs/featured', async (req, res) => {
  try {
    const jobs = await Job.find({ isActive: true }).sort({ applicantsCount: -1 }).limit(5);
    res.json(jobs);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/jobs/:id', async (req, res) => {
  try {
    const job = await Job.findById(req.params.id).populate('employerId', 'name email');
    if (!job) throw new Error('Job not found');
    res.json(job);
  } catch (error) {
    res.status(404).json({ error: error.message });
  }
});

// ==================== APPLICATION ENDPOINTS ====================

app.post('/api/jobs/:jobId/apply', authenticate, upload.single('resume'), async (req, res) => {
  try {
    const { coverLetter } = req.body;
    const resumeUrl = req.file ? `/uploads/${req.file.filename}` : null;

    const existingApplication = await Application.findOne({ jobId: req.params.jobId, userId: req.userId });
    if (existingApplication) throw new Error('Already applied');

    const application = new Application({
      jobId: req.params.jobId,
      userId: req.userId,
      resumeUrl,
      coverLetter
    });
    await application.save();

    await Job.findByIdAndUpdate(req.params.jobId, { $inc: { applicantsCount: 1 } });

    res.json(application);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/users/:userId/applications', authenticate, async (req, res) => {
  try {
    const applications = await Application.find({ userId: req.params.userId })
      .populate('jobId')
      .sort({ appliedDate: -1 });
    res.json(applications);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ==================== MESSAGE ENDPOINTS ====================

app.get('/api/messages/conversations/:userId', authenticate, async (req, res) => {
  try {
    const conversations = await Message.aggregate([
      {
        $match: {
          $or: [
            { senderId: mongoose.Types.ObjectId(req.params.userId) },
            { receiverId: mongoose.Types.ObjectId(req.params.userId) }
          ]
        }
      },
      { $sort: { createdAt: -1 } },
      {
        $group: {
          _id: {
            $cond: [
              { $eq: ['$senderId', mongoose.Types.ObjectId(req.params.userId)] },
              '$receiverId',
              '$senderId'
            ]
          },
          lastMessage: { $first: '$$ROOT' }
        }
      }
    ]);

    res.json(conversations);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/messages/send', authenticate, async (req, res) => {
  try {
    const { receiverId, message } = req.body;
    const newMessage = new Message({
      senderId: req.userId,
      receiverId,
      message
    });
    await newMessage.save();
    res.json(newMessage);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ==================== EMPLOYER ENDPOINTS ====================

app.post('/api/employer/jobs', authenticate, async (req, res) => {
  try {
    const user = await User.findById(req.userId);
    if (user.userType !== 'employer') throw new Error('Only employers can post jobs');

    const job = new Job({ ...req.body, employerId: req.userId });
    await job.save();
    res.json(job);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/employer/jobs', authenticate, async (req, res) => {
  try {
    const jobs = await Job.find({ employerId: req.userId }).sort({ postedDate: -1 });
    res.json(jobs);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/employer/applicants/:jobId', authenticate, async (req, res) => {
  try {
    const applicants = await Application.find({ jobId: req.params.jobId })
      .populate('userId', 'name email resumeUrl')
      .populate('jobId');
    res.json(applicants);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put('/api/employer/applications/:applicationId/status', authenticate, async (req, res) => {
  try {
    const { status } = req.body;
    const application = await Application.findByIdAndUpdate(
      req.params.applicationId,
      { status },
      { new: true }
    );
    res.json(application);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ==================== SAVED JOBS ENDPOINTS ====================

app.post('/api/jobs/:jobId/save', authenticate, async (req, res) => {
  try {
    await User.findByIdAndUpdate(req.userId, { $addToSet: { savedJobs: req.params.jobId } });
    res.json({ message: 'Job saved successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete('/api/jobs/:jobId/save', authenticate, async (req, res) => {
  try {
    await User.findByIdAndUpdate(req.userId, { $pull: { savedJobs: req.params.jobId } });
    res.json({ message: 'Job removed from saved' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/users/saved-jobs', authenticate, async (req, res) => {
  try {
    const user = await User.findById(req.userId).populate('savedJobs');
    res.json(user.savedJobs);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`✅ Server running on http://localhost:${PORT}`);
  console.log(`📝 API endpoints ready at http://localhost:${PORT}/api`);
});