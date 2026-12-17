import React from "react";

import "./CatalogPage.css";

import NavPanel from "../../components/NavPanel/NavPanel";
import MainBackgroundImage from "../../components/MainBackgroundImage/MainBackgroundImage";
import SearchBar from "../../components/SearchBar/SearchBar";
import FilterPanel from "../../components/FilterPanel/FilterPanel";
import ProductGrid from "../../components/ProductGrid/ProductGrid";
import Footer from "../../components/Footer/Footer";

function CatalogPage(props) {
  return (
    <>
      <header>
        <NavPanel
          getMaskForNumber={props.getMaskForNumber}
        />
        <MainBackgroundImage />
      </header>
      <main>
        <SearchBar>

        </SearchBar>
        <FilterPanel>

        </FilterPanel>
        <ProductGrid>

        </ProductGrid>
      </main>
      <footer>
        <Footer
          getMaskForNumber={props.getMaskForNumber}
        />
      </footer>

    </>
  );
}

export default CatalogPage;
