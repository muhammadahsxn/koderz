/**
 * Everything under /api/admin. The two checks below run before every admin
 * route, so a student who calls one directly gets 403 Forbidden.
 * Add a new admin route file here and it is protected too.
 */
const express = require("express");
const requireAuth = require("../../middleware/requireAuth");
const requireAdmin = require("../../middleware/requireAdmin");

const router = express.Router();

router.use(requireAuth, requireAdmin);

router.use("/stats", require("./stats"));
router.use("/users", require("./users"));
router.use("/lessons", require("./lessons"));
router.use("/exercises", require("./exercises"));
router.use("/content", require("./content"));

module.exports = router;
