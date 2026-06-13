defmodule EcohabitsWeb.HabitLive.Index do
  use EcohabitsWeb, :live_view

  alias Ecohabits.Habits
  alias Ecohabits.Habits.Habit

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="space-y-6">
        <div class="flex flex-wrap items-end justify-between gap-4">
          <div>
            <h1 class="text-3xl font-bold tracking-tight">Habitos Sustentaveis</h1>
            <p class="mt-1 text-base-content/60">Explore e filtre habitos da comunidade</p>
          </div>
          <.link navigate={~p"/habits/new"} class="btn btn-primary rounded-full shadow-md">
            <.icon name="hero-plus" class="size-4" /> Novo habito
          </.link>
        </div>

        <.form for={%{}} id="filter-form" phx-change="filter">
          <div class="eco-card flex flex-wrap items-center gap-3 p-4">
            <.icon name="hero-funnel" class="size-5 text-primary" />
            <select name="category" class="select select-bordered flex-1 rounded-full border-base-300">
              <option value="" selected={@selected_category == ""}>Todas as categorias</option>
              <%= for {value, label} <- Habit.category_labels() do %>
                <option value={value} selected={@selected_category == value}>{label}</option>
              <% end %>
            </select>
          </div>
        </.form>

        <div id="habits-list" class="grid gap-4">
          <%= if @habits == [] do %>
            <div class="eco-card border-dashed p-12 text-center">
              <.icon name="hero-leaf" class="mx-auto size-12 text-base-content/20" />
              <p class="mt-4 text-base-content/60">Nenhum habito encontrado.</p>
              <.link navigate={~p"/habits/new"} class="btn btn-primary btn-sm mt-4 rounded-full">
                Criar habito
              </.link>
            </div>
          <% else %>
            <%= for habit <- @habits do %>
              <div id={"habit-#{habit.id}"} class="eco-card p-5 sm:p-6">
                <div class="flex flex-wrap items-start justify-between gap-4">
                  <div class="flex gap-4">
                    <div class={"flex size-12 shrink-0 items-center justify-center rounded-2xl border category-#{habit.category}"}>
                      <.icon name="hero-sparkles" class="size-6" />
                    </div>
                    <div>
                      <div class="mb-2 flex flex-wrap items-center gap-2">
                        <span class={"rounded-full border px-2.5 py-0.5 text-xs font-semibold category-#{habit.category}"}>
                          {Map.get(Habit.category_labels(), habit.category, habit.category)}
                        </span>
                        <span class="rounded-full bg-primary/10 px-2.5 py-0.5 text-xs font-bold text-primary">
                          {habit.points} pts
                        </span>
                      </div>
                      <h3 class="text-lg font-bold">{habit.name}</h3>
                      <p class="mt-1 text-sm leading-relaxed text-base-content/70">{habit.description}</p>
                      <p class="mt-3 flex items-center gap-1.5 text-xs text-base-content/50">
                        <.icon name="hero-user" class="size-3.5" />
                        {habit.user.name || habit.user.email}
                      </p>
                    </div>
                  </div>

                  <%= if Habits.owned_by?(@current_scope, habit) do %>
                    <div class="flex gap-2">
                      <.link
                        navigate={~p"/habits/#{habit.id}/edit"}
                        class="btn btn-sm btn-ghost rounded-full"
                      >
                        <.icon name="hero-pencil-square" class="size-4" /> Editar
                      </.link>
                      <button
                        phx-click="delete"
                        phx-value-id={habit.id}
                        data-confirm="Tem certeza que deseja remover este habito?"
                        class="btn btn-sm btn-ghost rounded-full text-error hover:bg-error/10"
                      >
                        <.icon name="hero-trash" class="size-4" /> Remover
                      </button>
                    </div>
                  <% end %>
                </div>
              </div>
            <% end %>
          <% end %>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:selected_category, "")
     |> assign(:habits, Habits.list_habits(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("filter", %{"category" => category}, socket) do
    habits = Habits.list_habits(socket.assigns.current_scope, category: category)

    {:noreply,
     socket
     |> assign(:selected_category, category)
     |> assign(:habits, habits)}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    habit = Habits.get_habit!(socket.assigns.current_scope, id)

    case Habits.delete_habit(socket.assigns.current_scope, habit) do
      {:ok, _} ->
        habits =
          Habits.list_habits(socket.assigns.current_scope,
            category: socket.assigns.selected_category
          )

        {:noreply,
         socket
         |> put_flash(:info, "Habito removido com sucesso.")
         |> assign(:habits, habits)}

      {:error, :unauthorized} ->
        {:noreply, put_flash(socket, :error, "Voce so pode remover habitos que voce criou.")}
    end
  end
end
