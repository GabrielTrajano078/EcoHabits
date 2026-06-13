defmodule EcohabitsWeb.CommunityLive do
  use EcohabitsWeb, :live_view

  alias Ecohabits.Habits.Habit
  alias Ecohabits.Tracking

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="space-y-6">
        <div>
          <h1 class="text-3xl font-bold tracking-tight">Feed Comunitario</h1>
          <p class="mt-1 text-base-content/60">Acompanhe em tempo real os check-ins da comunidade</p>
        </div>

        <div class="eco-card flex items-center gap-3 border-primary/20 bg-primary/5 px-5 py-3">
          <span class="relative flex size-3">
            <span class="absolute inline-flex size-full animate-ping rounded-full bg-primary opacity-75"></span>
            <span class="relative inline-flex size-3 rounded-full bg-primary"></span>
          </span>
          <p class="text-sm font-medium text-primary">Atualizacoes em tempo real via PubSub</p>
        </div>

        <div id="community-feed" phx-update="stream" class="space-y-3">
          <div class="eco-card hidden border-dashed p-12 text-center only:block">
            <.icon name="hero-users" class="mx-auto size-12 text-base-content/20" />
            <p class="mt-4 text-base-content/60">Nenhum check-in registrado ainda. Seja o primeiro!</p>
            <.link navigate={~p"/dashboard"} class="btn btn-primary btn-sm mt-4 rounded-full">
              Fazer check-in
            </.link>
          </div>
          <div
            :for={{id, check_in} <- @streams.feed}
            id={id}
            class="eco-card p-4"
          >
            <div class="flex items-start gap-3">
              <div class="flex size-11 shrink-0 items-center justify-center rounded-xl bg-primary/10 text-lg font-bold text-primary">
                {String.first(check_in.user.name || "?")}
              </div>
              <div class="min-w-0 flex-1">
                <p class="font-medium">
                  <span class="font-bold">{check_in.user.name || check_in.user.email}</span>
                  <span class="font-normal text-base-content/60"> praticou </span>
                  {check_in.habit.name}
                </p>
                <div class="mt-1.5 flex flex-wrap items-center gap-2">
                  <span class={"rounded-full border px-2 py-0.5 text-xs font-medium category-#{check_in.habit.category}"}>
                    {Map.get(Habit.category_labels(), check_in.habit.category)}
                  </span>
                  <span class="text-xs font-bold text-primary">+{check_in.habit.points} pts</span>
                </div>
                <p class="mt-1 text-xs text-base-content/40">
                  {format_datetime(check_in.inserted_at)}
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: Tracking.subscribe_feed()

    check_ins = Tracking.list_recent_check_ins(30)

    {:ok, stream(socket, :feed, check_ins, reset: true)}
  end

  @impl true
  def handle_info({:new_check_in, check_in}, socket) do
    {:noreply, stream_insert(socket, :feed, check_in, at: 0)}
  end

  defp format_datetime(datetime) do
    Calendar.strftime(datetime, "%d/%m/%Y %H:%M")
  end
end
