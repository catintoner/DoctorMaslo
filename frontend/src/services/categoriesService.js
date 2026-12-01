import { apiRequest } from "./httpClient";

async function getMainCategoriesCards() {
  return await apiRequest("/categories/getMainCategoriesCards");
}

export { getMainCategoriesCards };
