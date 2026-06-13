defmodule EcohabitsWeb.Layouts do
  @moduledoc """
  Layouts e componentes de navegacao da aplicacao EcoHabits.
  """
  use EcohabitsWeb, :html

  embed_templates "layouts/*"

  attr :flash, :map, required: true
  attr :current_scope, :map, default: nil
  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <div class="flex min-h-screen flex-col">
      <header class="sticky top-0 z-50 border-b border-base-300/50 bg-base-100/80 backdrop-blur-xl">
        <div class="mx-auto flex max-w-6xl items-center justify-between gap-4 px-4 py-3 sm:px-6">
          <.link navigate={~p"/"} class="group flex items-center gap-2.5">
            <div class="flex size-9 items-center justify-center rounded-xl bg-primary text-primary-content shadow-md transition-transform group-hover:scale-105">
              <.icon name="hero-globe-americas" class="size-5" />
            </div>
            <div class="leading-tight">
              <span class="block text-base font-bold tracking-tight text-base-content">EcoHabits</span>
              <span class="hidden text-[10px] font-medium uppercase tracking-widest text-base-content/50 sm:block">
                Habitos sustentaveis
              </span>
            </div>
          </.link>

          <%= if @current_scope && @current_scope.user do %>
            <nav class="hidden items-center gap-1 md:flex">
              <.nav_link navigate={~p"/dashboard"} label="Dashboard" icon="hero-chart-bar-square" />
              <.nav_link navigate={~p"/habits"} label="Habitos" icon="hero-leaf" />
              <.nav_link navigate={~p"/community"} label="Comunidade" icon="hero-users" />
              <.nav_link navigate={~p"/profile"} label="Perfil" icon="hero-user-circle" />
            </nav>
          <% end %>

          <div class="flex items-center gap-2">
            <.theme_toggle />
            <%= if @current_scope && @current_scope.user do %>
              <div class="hidden items-center gap-2 sm:flex">
                <div class="flex size-8 items-center justify-center rounded-full bg-primary/15 text-sm font-bold text-primary">
                  {String.first(@current_scope.user.name || "?")}
                </div>
                <span class="max-w-[120px] truncate text-sm font-medium text-base-content/80">
                  {@current_scope.user.name || @current_scope.user.email}
                </span>
              </div>
              <.link href={~p"/users/log-out"} method="delete" class="btn btn-ghost btn-sm rounded-full">
                Sair
              </.link>
            <% else %>
              <.link navigate={~p"/users/log-in"} class="btn btn-ghost btn-sm rounded-full">
                Entrar
              </.link>
              <.link navigate={~p"/users/register"} class="btn btn-primary btn-sm rounded-full shadow-md">
                Cadastrar
              </.link>
            <% end %>
          </div>
        </div>

        <%= if @current_scope && @current_scope.user do %>
          <nav class="flex gap-1 overflow-x-auto border-t border-base-300/40 px-4 py-2 md:hidden">
            <.nav_link navigate={~p"/dashboard"} label="Dashboard" icon="hero-chart-bar-square" mobile />
            <.nav_link navigate={~p"/habits"} label="Habitos" icon="hero-leaf" mobile />
            <.nav_link navigate={~p"/community"} label="Comunidade" icon="hero-users" mobile />
            <.nav_link navigate={~p"/profile"} label="Perfil" icon="hero-user-circle" mobile />
          </nav>
        <% end %>
      </header>

      <main class="mx-auto w-full max-w-6xl flex-1 px-4 py-8 sm:px-6 sm:py-10">
        {render_slot(@inner_block)}
      </main>

      <footer class="border-t border-base-300/50 bg-base-100/60 py-6 text-center text-sm text-base-content/50">
        <p>EcoHabits · Trabalho Final Programacao Funcional</p>
        <p class="mt-1 text-xs">Phoenix LiveView · Elixir · PostgreSQL</p>
      </footer>

      <.flash_group flash={@flash} />
    </div>
    """
  end

  attr :navigate, :string, required: true
  attr :label, :string, required: true
  attr :icon, :string, required: true
  attr :mobile, :boolean, default: false

  defp nav_link(assigns) do
    ~H"""
    <.link
      navigate={@navigate}
      class={[
        "flex shrink-0 items-center gap-1.5 rounded-full px-3 py-2 text-sm font-medium transition-all",
        "text-base-content/70 hover:bg-primary/10 hover:text-primary",
        @mobile && "text-xs"
      ]}
    >
      <.icon name={@icon} class="size-4" />
      {@label}
    </.link>
    """
  end

  attr :flash, :map, required: true
  attr :id, :string, default: "flash-group"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("Sem conexao com a internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Tentando reconectar...")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Algo deu errado!")}
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Tentando reconectar...")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  def theme_toggle(assigns) do
    ~H"""
    <div class="flex items-center rounded-full border border-base-300/60 bg-base-200/80 p-0.5">
      <button
        class="rounded-full p-1.5 text-base-content/50 transition hover:text-primary"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
        aria-label="Tema claro"
      >
        <.icon name="hero-sun-micro" class="size-4" />
      </button>
      <button
        class="rounded-full p-1.5 text-base-content/50 transition hover:text-primary"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
        aria-label="Tema escuro"
      >
        <.icon name="hero-moon-micro" class="size-4" />
      </button>
    </div>
    """
  end
end
