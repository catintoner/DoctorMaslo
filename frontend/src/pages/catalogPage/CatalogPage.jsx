import React from "react";

import "./CatalogPage.css";

import NavPanel from "../../components/NavPanel/NavPanel";
import MainBackgroundImage from "../../components/MainBackgroundImage/MainBackgroundImage";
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
        <section className="notFound__mainText">
          <p className="text__section">Ой!</p>
          <p className="text__section">404</p>
        </section>
        <figure className="notFound__content">
          <div className="notFound__textBlock">
            <figcaption className="notFound__description">i am a catalog!!</figcaption>
            <button className="notFound__backButton"
              onClick={props.handleGoBack}
            >Вернуться обратно</button>
          </div>
        </figure>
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
