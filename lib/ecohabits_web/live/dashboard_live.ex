defmodule EcohabitsWeb.DashboardLive do
  use EcohabitsWeb, :live_view

  alias Ecohabits.Habits
  alias Ecohabits.Habits.Habit
  alias Ecohabits.Tracking

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="space-y-8">
        <div>
          <h1 class="text-3xl font-bold tracking-tight">Meu Dashboard</h1>
          <p class="mt-1 text-base-content/60">Check-in diario e acompanhamento da sua semana</p>
        </div>

        <div class="grid gap-4 sm:grid-cols-2">
          <div class="eco-stat-card bg-gradient-to-br from-primary to-primary/80 text-primary-content">
            <div class="absolute -right-4 -top-4 size-24 rounded-full bg-white/10"></div>
            <div class="relative">
              <div class="flex items-center gap-2 text-primary-content/80">
                <.icon name="hero-calendar-days" class="size-5" />
                <p class="text-sm font-medium">Pontuacao desta semana</p>
              </div>
              <p class="mt-2 text-5xl font-extrabold">{@week_score}</p>
              <p class="text-sm text-primary-content/70">pontos</p>
            </div>
          </div>

          <div class="eco-stat-card eco-card">
            <div class="flex items-center gap-2 text-base-content/60">
              <.icon name="hero-trophy" class="size-5 text-primary" />
              <p class="text-sm font-medium">Pontuacao total</p>
            </div>
            <p class="mt-2 text-5xl font-extrabold text-primary">{@total_score}</p>
            <p class="text-sm text-base-content/60">pontos acumulados</p>
          </div>
        </div>

        <section class="space-y-4">
          <h2 class="flex items-center gap-2 text-lg font-bold">
            <.icon name="hero-check-circle" class="size-5 text-primary" />
            Check-in de hoje
          </h2>
          <div id="check-in-list" class="grid gap-3">
            <%= if @habits == [] do %>
              <div class="eco-card p-8 text-center text-base-content/60">
                Nenhum habito cadastrado ainda.
                <.link navigate={~p"/habits/new"} class="mt-2 block font-semibold text-primary">
                  Criar primeiro habito
                </.link>
              </div>
            <% else %>
              <%= for habit <- @habits do %>
                <div
                  id={"check-in-habit-#{habit.id}"}
                  class="eco-card flex flex-wrap items-center justify-between gap-3 p-4"
                >
                  <div class="flex items-center gap-3">
                    <div class={"flex size-10 items-center justify-center rounded-xl border category-#{habit.category}"}>
                      <.icon name="hero-leaf" class="size-5" />
                    </div>
                    <div>
                      <p class="font-semibold">{habit.name}</p>
                      <p class="text-sm text-base-content/60">
                        {Map.get(Habit.category_labels(), habit.category)} · {habit.points} pts
                      </p>
                    </div>
                  </div>
                  <%= if MapSet.member?(@checked_in_ids, habit.id) do %>
                    <span class="badge badge-success gap-1 rounded-full px-3 py-3">
                      <.icon name="hero-check-circle" class="size-4" /> Feito hoje
                    </span>
                  <% else %>
                    <button
                      phx-click="check_in"
                      phx-value-habit-id={habit.id}
                      class="btn btn-primary btn-sm rounded-full shadow-sm"
                    >
                      Fazer check-in
                    </button>
                  <% end %>
                </div>
              <% end %>
            <% end %>
          </div>
        </section>

        <section class="space-y-4">
          <h2 class="flex items-center gap-2 text-lg font-bold">
            <.icon name="hero-clock" class="size-5 text-primary" />
            Historico de check-ins
          </h2>
          <div id="check-in-history" class="space-y-2">
            <%= if @check_ins == [] do %>
              <div class="eco-card p-6 text-center text-base-content/60">
                Nenhum check-in registrado ainda.
              </div>
            <% else %>
              <%= for check_in <- @check_ins do %>
                <div class="eco-card flex items-center justify-between px-5 py-4">
                  <div class="flex items-center gap-3">
                    <div class="flex size-9 items-center justify-center rounded-full bg-primary/10 text-sm font-bold text-primary">
                      +{check_in.habit.points}
                    </div>
                    <div>
                      <p class="font-medium">{check_in.habit.name}</p>
                      <p class="text-sm text-base-content/60">
                        {Calendar.strftime(check_in.check_in_date, "%d/%m/%Y")}
                      </p>
                    </div>
                  </div>
                </div>
              <% end %>
            <% end %>
          </div>
        </section>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    scope = socket.assigns.current_scope

    {:ok,
     socket
     |> assign(:habits, Habits.list_habits(scope))
     |> assign(:check_ins, Tracking.list_user_check_ins(scope))
     |> assign(:week_score, Tracking.week_score(scope))
     |> assign(:total_score, Tracking.total_score(scope))
     |> assign(:checked_in_ids, Tracking.checked_in_habit_ids_today(scope))}
  end

  @impl true
  def handle_event("check_in", %{"habit-id" => habit_id}, socket) do
    scope = socket.assigns.current_scope

    case Tracking.create_check_in(scope, String.to_integer(habit_id)) do
      {:ok, _check_in} ->
        {:noreply,
         socket
         |> put_flash(:info, "Check-in registrado!")
         |> assign(:check_ins, Tracking.list_user_check_ins(scope))
         |> assign(:week_score, Tracking.week_score(scope))
         |> assign(:total_score, Tracking.total_score(scope))
         |> assign(:checked_in_ids, Tracking.checked_in_habit_ids_today(scope))}

      {:error, :already_checked_in} ->
        {:noreply, put_flash(socket, :error, "Voce ja fez check-in neste habito hoje.")}

      {:error, %Ecto.Changeset{}} ->
        {:noreply, put_flash(socket, :error, "Nao foi possivel registrar o check-in.")}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Habito nao encontrado.")}
    end
  end
end
