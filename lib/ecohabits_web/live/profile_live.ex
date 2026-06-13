defmodule EcohabitsWeb.ProfileLive do
  use EcohabitsWeb, :live_view

  alias Ecohabits.Accounts
  alias Ecohabits.Tracking

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="mx-auto max-w-2xl space-y-6">
        <div>
          <h1 class="text-3xl font-bold tracking-tight">Meu Perfil</h1>
          <p class="mt-1 text-base-content/60">Gerencie suas informacoes e acompanhe sua pontuacao</p>
        </div>

        <div class="eco-card overflow-hidden p-0">
          <div class="bg-gradient-to-r from-primary/10 to-primary/5 px-6 py-8">
            <div class="flex items-center gap-4">
              <div class="flex size-20 items-center justify-center rounded-2xl bg-primary text-3xl font-bold text-primary-content shadow-lg">
                {String.first(@user.name || "?")}
              </div>
              <div>
                <h2 class="text-2xl font-bold">{@user.name}</h2>
                <p class="text-base-content/60">{@user.email}</p>
              </div>
            </div>
          </div>

          <div class="grid grid-cols-1 divide-y divide-base-300 sm:grid-cols-1">
            <div class="flex items-center justify-between px-6 py-5">
              <div>
                <p class="text-sm font-medium text-base-content/60">Pontuacao total</p>
                <p class="text-3xl font-extrabold text-primary">{@total_score}</p>
              </div>
              <div class="flex size-12 items-center justify-center rounded-2xl bg-primary/10">
                <.icon name="hero-trophy" class="size-6 text-primary" />
              </div>
            </div>
          </div>
        </div>

        <div class="eco-card p-6">
          <h3 class="mb-4 font-bold">Sobre voce</h3>
          <.form for={@form} id="profile-form" phx-submit="save" phx-change="validate" class="space-y-4">
            <.input
              field={@form[:bio]}
              type="textarea"
              label="Bio"
              placeholder="Conte um pouco sobre seus habitos sustentaveis..."
            />
            <.button phx-disable-with="Salvando..." class="btn btn-primary rounded-full shadow-md">
              Salvar bio
            </.button>
          </.form>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    user = socket.assigns.current_scope.user
    total_score = Tracking.total_score(socket.assigns.current_scope)

    {:ok,
     socket
     |> assign(:user, user)
     |> assign(:total_score, total_score)
     |> assign_form(Accounts.change_user_profile(user))}
  end

  @impl true
  def handle_event("validate", %{"user" => params}, socket) do
    changeset =
      socket.assigns.user
      |> Accounts.change_user_profile(params)
      |> Map.put(:action, :validate)

    {:noreply, assign_form(socket, changeset)}
  end

  def handle_event("save", %{"user" => params}, socket) do
    case Accounts.update_user_profile(socket.assigns.user, params) do
      {:ok, user} ->
        {:noreply,
         socket
         |> assign(:user, user)
         |> put_flash(:info, "Perfil atualizado com sucesso!")
         |> assign_form(Accounts.change_user_profile(user))}

      {:error, changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  defp assign_form(socket, changeset) do
    assign(socket, form: to_form(changeset, as: "user"))
  end
end
