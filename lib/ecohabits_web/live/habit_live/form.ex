defmodule EcohabitsWeb.HabitLive.Form do
  use EcohabitsWeb, :live_view

  alias Ecohabits.Habits
  alias Ecohabits.Habits.Habit

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="mx-auto max-w-lg space-y-6">
        <div>
          <h1 class="text-3xl font-bold tracking-tight">{@page_title}</h1>
          <p class="mt-1 text-base-content/60">Preencha os dados do habito sustentavel</p>
        </div>

        <div class="eco-card p-6 sm:p-8">
          <.form for={@form} id="habit-form" phx-submit="save" phx-change="validate" class="space-y-4">
            <.input field={@form[:name]} type="text" label="Nome" required phx-mounted={JS.focus()} />
            <.input field={@form[:description]} type="textarea" label="Descricao" required />
            <.input
              field={@form[:category]}
              type="select"
              label="Categoria"
              options={category_options()}
              prompt="Selecione uma categoria"
              required
            />
            <.input field={@form[:points]} type="number" label="Pontos" min="1" max="100" required />
            <div class="flex gap-3 pt-2">
              <.button phx-disable-with="Salvando..." class="btn btn-primary flex-1 rounded-full shadow-md">
                Salvar
              </.button>
              <.link navigate={~p"/habits"} class="btn btn-ghost rounded-full">Cancelar</.link>
            </div>
          </.form>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    changeset = Habits.change_habit(%Habit{})

    socket
    |> assign(:page_title, "Novo Habito")
    |> assign(:habit, %Habit{})
    |> assign_form(changeset)
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    habit = Habits.get_habit!(socket.assigns.current_scope, id)

    unless Habits.owned_by?(socket.assigns.current_scope, habit) do
      raise Phoenix.Router.NoRouteError
    end

    socket
    |> assign(:page_title, "Editar Habito")
    |> assign(:habit, habit)
    |> assign_form(Habits.change_habit(habit))
  end

  @impl true
  def handle_event("validate", %{"habit" => params}, socket) do
    changeset =
      socket.assigns.habit
      |> Habits.change_habit(params)
      |> Map.put(:action, :validate)

    {:noreply, assign_form(socket, changeset)}
  end

  def handle_event("save", %{"habit" => params}, socket) do
    save_habit(socket, socket.assigns.live_action, params)
  end

  defp save_habit(socket, :new, params) do
    case Habits.create_habit(socket.assigns.current_scope, params) do
      {:ok, _habit} ->
        {:noreply,
         socket
         |> put_flash(:info, "Habito criado com sucesso!")
         |> push_navigate(to: ~p"/habits")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  defp save_habit(socket, :edit, params) do
    case Habits.update_habit(socket.assigns.current_scope, socket.assigns.habit, params) do
      {:ok, _habit} ->
        {:noreply,
         socket
         |> put_flash(:info, "Habito atualizado com sucesso!")
         |> push_navigate(to: ~p"/habits")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_form(socket, changeset)}

      {:error, :unauthorized} ->
        {:noreply, put_flash(socket, :error, "Voce so pode editar habitos que voce criou.")}
    end
  end

  defp assign_form(socket, changeset) do
    assign(socket, form: to_form(changeset, as: "habit"))
  end

  defp category_options do
    Habit.category_labels()
    |> Enum.map(fn {value, label} -> {label, value} end)
  end
end
