defmodule EcohabitsWeb.UserLive.Registration do
  use EcohabitsWeb, :live_view

  alias Ecohabits.Accounts
  alias Ecohabits.Accounts.User

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="eco-auth-card">
        <div class="mb-8 text-center">
          <div class="mx-auto mb-4 flex size-14 items-center justify-center rounded-2xl bg-primary/10 text-primary">
            <.icon name="hero-user-plus" class="size-7" />
          </div>
          <h1 class="text-2xl font-bold">Criar conta</h1>
          <p class="mt-2 text-sm text-base-content/60">
            Ja tem conta?
            <.link navigate={~p"/users/log-in"} class="font-semibold text-primary hover:underline">
              Entrar
            </.link>
          </p>
        </div>

        <.form for={@form} id="registration-form" phx-submit="save" phx-change="validate" class="space-y-4">
          <.input field={@form[:name]} type="text" label="Nome" required phx-mounted={JS.focus()} />
          <.input field={@form[:email]} type="email" label="Email" autocomplete="username" required />
          <.input field={@form[:password]} type="password" label="Senha" autocomplete="new-password" required />
          <.input
            field={@form[:password_confirmation]}
            type="password"
            label="Confirmar senha"
            autocomplete="new-password"
            required
          />
          <.button phx-disable-with="Criando conta..." class="btn btn-primary mt-2 w-full rounded-full shadow-md">
            Criar conta
          </.button>
        </.form>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, %{assigns: %{current_scope: %{user: user}}} = socket)
      when not is_nil(user) do
    {:ok, redirect(socket, to: EcohabitsWeb.UserAuth.signed_in_path(socket))}
  end

  def mount(_params, _session, socket) do
    changeset = Accounts.change_user_registration(%User{}, %{}, validate_unique: false)
    {:ok, assign_form(socket, changeset), temporary_assigns: [form: nil]}
  end

  @impl true
  def handle_event("save", %{"user" => user_params}, socket) do
    case Accounts.register_user(user_params) do
      {:ok, user} ->
        {:noreply,
         socket
         |> put_flash(:info, "Conta criada com sucesso! Faca login para continuar.")
         |> push_navigate(to: ~p"/users/log-in?email=#{user.email}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  def handle_event("validate", %{"user" => user_params}, socket) do
    changeset =
      Accounts.change_user_registration(%User{}, user_params, validate_unique: false)
      |> Map.put(:action, :validate)

    {:noreply, assign_form(socket, changeset)}
  end

  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    assign(socket, form: to_form(changeset, as: "user"))
  end
end
