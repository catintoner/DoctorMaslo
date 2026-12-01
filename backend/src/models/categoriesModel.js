const db = require("../config/db");

class CategoriesModel {
    constructor() {
        this.table = "categories";
    }

     async getMainCategoriesCards() {
        try {
            return await db(this.table)
                .select("id", "name", "description", "image_url as picture")
                .where("show_on_main", true)
                .orderBy("sort_order", "asc");
        } catch (error) {
            console.error("Ошибка в getMainCategoriesCards:", error);
            throw error;
        }
    }
}
module.exports = new CategoriesModel();