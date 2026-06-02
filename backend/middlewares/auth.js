const jwt = require('jsonwebtoken');
const { response } = require("../helpers/response.formatter");

module.exports = {
    verifyToken: async (req, res, next) => {
        let token = req.header('Authorization')
        if (!token) {
            return res.status(401).json(response(401, 'Unauthorized'))
        }

        try {
            if (token.startsWith('Bearer')) {
                token = token.slice(7, token.length);
            }
            const decoded = jwt.verify(token, process.env.JWT_SECRET);
            req.userId = decoded.userId;
            //verifikasi role
            req.userRole = decoded.role;
            next();
        } catch (error) {
            return res.status(401).json(response(401, 'Unauthorized'))
        }
    },

    // method adminonly
    adminOnly: (req, res, next) => {
        if (req.userRole !== 'admin') {
            return res.status(403).json(response(403, 'akses ditolak, kau member aku admin'));
        }
        next();
    }
}