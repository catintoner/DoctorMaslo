const express = require("express");
const router = express.Router();
const categoriesController = require("../controllers/categoriesController");

router.get("/getMainCategoriesCards", categoriesController.getMainCategoriesCards);

module.exports = router;