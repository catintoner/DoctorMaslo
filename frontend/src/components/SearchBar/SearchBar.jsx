import "./SearchBar.css";

function SearchBar() {

  return (
    <div className="container">
      <form
        className='searchBar__container'
        onSubmit={console.log("submit")}
      >
        <div className="searchBar__search-string">
          <input
            className="searchBar__input"
            id="input"
            name="input"
            placeholder="Search"
            type="text"
            autoComplete="off"
            value={1}
            onChange={(evt) => console.log(evt)}
          >
          </input>
          <input
            className="searchBar__icon"
            type="submit"
            value=""
          >
          </input>
        </div>
      </form>
    </div>
  );
};

export default SearchBar;
