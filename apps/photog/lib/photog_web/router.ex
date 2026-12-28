defmodule PhotogWeb.Router do
  use PhotogWeb, :router

  pipeline :browser do
    plug(:accepts, ["html"])
    plug(:fetch_session)
    plug(:fetch_flash)
    plug(:protect_from_forgery)
    plug(:put_secure_browser_headers)
    plug(:put_root_layout, {PhotogWeb.LayoutView, :app})
  end

  pipeline :api do
    plug(:accepts, ["json"])
    plug(:fetch_session)
    plug(:protect_from_forgery)
  end

  pipeline :authenticate do
    plug(GrenadierWeb.Plugs.Authenticate)
  end

  pipeline :authenticate_with_cache do
    plug(GrenadierWeb.Plugs.Authenticate, disable_cache: false)
  end

  scope "/media", PhotogWeb do
    pipe_through(:fetch_session)
    pipe_through(:authenticate_with_cache)
    get("/thumbnails/*path", StaticFileController, :serve_thumbnail, log: false)
    get("/images/*path", StaticFileController, :serve_image, log: false)
  end

  # Other scopes may use custom stacks.
  scope "/api", PhotogWeb do
    pipe_through(:api)
    pipe_through(:authenticate)

    # has to be here so it doesn't conflict with import show route
    get("/imports/last", ImportController, :show_last)
    get("/albums/count", AlbumController, :count)
    get("/images/count", ImageController, :count)
    get("/imports/count", ImportController, :count)
    get("/images/search", ImageController, :search)
    get("/albums/search", AlbumController, :search)
    get("/albums/fresh", AlbumController, :index_fresh)
    get("/persons/favorites", PersonController, :favorites_index)
    patch("/images/date", ImageController, :update_dates)

    resources("/images", ImageController, only: [:index, :show, :update])
    resources("/albums", AlbumController)
    resources("/clans", ClanController)
    resources("/persons", PersonController)
    resources("/clan_persons", ClanPersonController, only: [:index, :show])
    resources("/person_images", PersonImageController, only: [:index, :show, :create])
    resources("/album_images", AlbumImageController, only: [:index, :show, :create])
    resources("/imports", ImportController, only: [:index, :show, :update])
    resources("/tags", TagController)
    resources("/album_tags", AlbumTagController, only: [:index, :show, :create])

    # Image preview popup content (list of albums or persons)
    get("/images/:id/parents", ImageController, :parents_for)

    # Images
    get("/images/:id/exif", ImageController, :exif_for)
    get("/images/years/:year", ImageController, :images_for_year)
    get("/images/years/:year/count", ImageController, :images_for_year_count)
    get("/images/years/:year/persons/:person", ImageController, :images_for_year_and_person)

    get(
      "/images/years/:year/persons/:person/count",
      ImageController,
      :images_for_year_and_person_count
    )

    get("/images/date/:month/:day", ImageController, :images_for_date)
    get("/images/date/:month/:day/count", ImageController, :images_for_date_count)

    # Albums
    get("/albums/years/index", YearController, :albums_years_list)
    get("/albums/years/:year", AlbumController, :albums_for_year)
    get("/albums/years/:year/count", AlbumController, :albums_for_year_count)

    # Items for model
    get("/albums/:id/images", AlbumController, :images_for)
    get("/clans/:id/images", ClanController, :images_for)
    get("/persons/:id/images/favorites/count", PersonController, :favorite_images_for_count)
    get("/persons/:id/images/favorites", PersonController, :favorite_images_for)
    get("/persons/:id/images", PersonController, :images_for)
    get("/imports/:id/images", ImportController, :images_for)
    get("/tags/:id/albums", TagController, :albums_for)
    get("/tags/:id/images", TagController, :images_for)

    # Replace clan persons
    put("/clans/:id/persons", ClanController, :replace_persons)

    # Reorder album images
    patch("/albums/:id/images/reorder", AlbumController, :reorder_images)

    # Replace album tags
    put("/albums/:id/tags", AlbumController, :replace_tags)

    # Reorder album tags
    patch("/tags/:id/albums/reorder", TagController, :reorder_albums)

    # Remove album tags
    delete("/tags/:id/albums", TagController, :remove_albums_from_tag)

    # Edit album images
    post("/images/:id/albums", ImageController, :add_albums)
    delete("/albums/:id/images", AlbumController, :remove_images_from_album)

    # Edit person images
    post("/images/:id/persons", ImageController, :add_persons)
    delete("/persons/:id/images", PersonController, :remove_images_from_person)

    # Album years
    delete("/years/:year", YearController, :delete)
    put("/years/:id", YearController, :put)

    # B2
    get("/b2/download_token", B2Controller, :download_token)
  end

  scope "/", PhotogWeb do
    pipe_through(:browser)
    pipe_through(:authenticate)

    # catch all requests and send index page for single page application
    # note this has to be the last route, since routes declared after this one won't be triggered
    # https://elixirforum.com/t/how-to-change-routes-for-single-page-application/3954
    get("/*path", PageController, :index)
  end
end
