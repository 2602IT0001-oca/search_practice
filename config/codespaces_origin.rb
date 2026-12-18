# Codespaces can rewrite Origin to localhost while retaining the public host.
class CodespacesOrigin
  def initialize(app, host)
    @app = app
    @public_origin = "https://#{host}"
  end

  def call(env)
    if env["HTTP_ORIGIN"] == "https://localhost:3000" &&
        ActionDispatch::Request.new(env).base_url == @public_origin
      env["HTTP_ORIGIN"] = @public_origin
    end

    @app.call(env)
  end
end
