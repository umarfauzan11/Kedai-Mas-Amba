const passwordHash = require('password-hash');
const jwt = require('jsonwebtoken');
const User = require("../models/User");
const Validator = require("fastest-validator");
const v = new Validator();
const { response } = require("../helpers/response.formatter");
require('dotenv').config();

module.exports = {
    register: async (req, res) => {
        try {
            const { username, email, password, full_name } = req.body;

            const schema = {
                username: { type: 'string', min: 3 },
                email: { type: 'email' },
                password: { type: 'string', min: 6 },
                full_name: { type: 'string', min: 3 }
            }
            const validate = v.validate({ username, email, password, full_name }, schema);
            if (validate.length > 0) {
                return res.status(400).json(response(400, 'error validasi', validate));
            }

            const existingUser = await User.findByUsername(username);
            if (existingUser) {
                return res.status(400).json(response(400, 'Username already exists'));
            }

            const existingEmail = await User.findByEmail(email);
            if (existingEmail) {
                return res.status(400).json(response(400, 'Email already exists'));
            }

            const hashedPassword = passwordHash.generate(password);
            const userId = await User.create({ username, email, password: hashedPassword, full_name });

            return res.status(201).json(response(201, 'created', { id: userId, username, email, full_name }));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    login: async (req, res) => {
        try {
            const { username, password } = req.body;

            const schema = {
                username: { type: 'string' },
                password: { type: 'string' }
            }
            const validate = v.validate({ username, password }, schema);
            if (validate.length > 0) {
                return res.status(400).json(response(400, 'error validasi', validate));
            }

            const user = await User.findByUsername(username);
            if (!user) {
                return res.status(400).json(response(400, 'User not found'));
            }

            const verified = passwordHash.verify(password, user.password);
            if (!verified) {
                return res.status(400).json(response(400, 'Invalid password'));
            }

            const token = jwt.sign(
                { userId: user.id, username: user.username, role: user.role }, 
                process.env.JWT_SECRET,
                { expiresIn: '24h' }
            );
            
            return res.status(200).json(response(200, 'loggedin', {
                user: { id: user.id, username: user.username, full_name: user.full_name, role: user.role },
                token: token
            }));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    getProfile: async (req, res) => {
        try {
            const user = await User.findById(req.userId);
            if (!user) {
                return res.status(404).json(response(404, 'User not found'));
            }
            return res.status(200).json(response(200, 'success', user));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    }
}