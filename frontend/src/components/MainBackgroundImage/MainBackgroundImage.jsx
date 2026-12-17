import "./MainBackgroundImage.css";

import mainHeaderImage from "../../images/header__mainImage.jpg";

function MainBackgroundImage() {
  return (
    <img className="mainImage" src={mainHeaderImage} alt="Девушка облокачивается на плакат с марками автохимии" />
  );
}

export default MainBackgroundImage;
