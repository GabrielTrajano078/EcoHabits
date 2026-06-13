defmodule EcohabitsWeb.UserLive.Login do
  use EcohabitsWeb, :live_view

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="eco-auth-card">
        <div class="mb-8 text-center">
          <div class="mx-auto mb-4 flex size-14 items-center justify-center rounded-2xl bg-primary/10 text-primary">
            <.icon name="hero-arrow-right-on-rectangle" class="size-7" />
          </div>
          <h1 class="text-2xl font-bold">Entrar</h1>
          <p class="mt-2 text-sm text-base-content/60">
            <%= if @current_scope do %>
              Reautentique-se para continuar.
            <% else %>
              Nao tem conta?
              <.link navigate={~p"/users/register"} class="font-semibold text-primary hover:underline">
                Cadastre-se
              </.link>
            <% end %>
          </p>
        </div>

        <.form
          :let={f}
          for={@form}
          id="login_form_password"
          action={~p"/users/log-in"}
          phx-submit="submit_password"
          phx-trigger-action={@trigger_submit}
          class="space-y-4"
        >
          <.input
            readonly={!!@current_scope}
            field={f[:email]}
            type="email"
            label="Email"
            autocomplete="username"
            spellcheck="false"
            required
            phx-mounted={JS.focus()}
          />
          <.input
            field={@form[:password]}
            type="password"
            label="Senha"
            autocomplete="current-password"
            spellcheck="false"
          />
          <.button
            class="btn btn-primary w-full rounded-full shadow-md"
            name={@form[:remember_me].name}
            value="true"
          >
            Entrar e permanecer logado
          </.button>
          <.button class="btn btn-ghost w-full rounded-full">
            Entrar apenas desta vez
          </.button>
        </.form>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    email =
      Phoenix.Flash.get(socket.assigns.flash, :email) ||
        get_in(socket.assigns, [:current_scope, Access.key(:user), Access.key(:email)])

    form = to_form(%{"email" => email}, as: "user")

    {:ok, assign(socket, form: form, trigger_submit: false)}
  end

  @impl true
  def handle_event("submit_password", _params, socket) do
    {:noreply, assign(socket, :trigger_submit, true)}
  end
end
