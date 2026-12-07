const categoriesModel = require("../models/categoriesModel");

class categoriesController {
    getMainCategoriesCards = async (request, response) => {
        try {
            const categories = await categoriesModel.getMainCategoriesCards();
            response.json(categories);
        } catch (err) {
            console.error(err);
            response.status(500).json({ error: "Ошибка при получении категорий" });
        }
    };
}

module.exports = new categoriesController();