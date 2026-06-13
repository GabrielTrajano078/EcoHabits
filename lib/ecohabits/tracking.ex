defmodule Ecohabits.Tracking do
  @moduledoc """
  Contexto de check-ins, pontuacao e feed comunitario.
  """

  import Ecto.Query, warn: false

  alias Ecohabits.Accounts
  alias Ecohabits.Habits
  alias Ecohabits.Habits.Habit
  alias Ecohabits.Repo
  alias Ecohabits.Tracking.CheckIn

  @feed_topic "community_feed"

  def subscribe_feed do
    Phoenix.PubSub.subscribe(Ecohabits.PubSub, @feed_topic)
  end

  def broadcast_check_in(check_in) do
    check_in = Repo.preload(check_in, [:user, :habit])
    Phoenix.PubSub.broadcast(Ecohabits.PubSub, @feed_topic, {:new_check_in, check_in})
  end

  def create_check_in(scope, habit_id) do
    today = Date.utc_today()

    with %Habit{} = _habit <- Habits.get_habit!(scope, habit_id),
         false <- checked_in_today?(scope, habit_id, today) do
      %CheckIn{user_id: scope.user.id}
      |> CheckIn.changeset(%{habit_id: habit_id, check_in_date: today})
      |> Repo.insert()
      |> case do
        {:ok, check_in} = result ->
          broadcast_check_in(check_in)
          result

        error ->
          error
      end
    else
      true -> {:error, :already_checked_in}
      _ -> {:error, :not_found}
    end
  end

  def list_user_check_ins(scope) do
    CheckIn
    |> where([c], c.user_id == ^scope.user.id)
    |> order_by([c], desc: c.check_in_date, desc: c.inserted_at)
    |> preload(habit: :user)
    |> Repo.all()
  end

  def list_recent_check_ins(limit \\ 20) do
    CheckIn
    |> order_by([c], desc: c.inserted_at)
    |> limit(^limit)
    |> preload([:user, :habit])
    |> Repo.all()
  end

  def week_score(scope) do
    {start_date, end_date} = current_week_range()

    from(c in CheckIn,
      join: h in assoc(c, :habit),
      where: c.user_id == ^scope.user.id,
      where: c.check_in_date >= ^start_date and c.check_in_date <= ^end_date,
      select: coalesce(sum(h.points), 0)
    )
    |> Repo.one()
  end

  def total_score(scope) do
    Accounts.total_score(scope.user)
  end

  def checked_in_today?(scope, habit_id, date \\ Date.utc_today()) do
    Repo.exists?(
      from c in CheckIn,
        where: c.user_id == ^scope.user.id,
        where: c.habit_id == ^habit_id,
        where: c.check_in_date == ^date
    )
  end

  def checked_in_habit_ids_today(scope) do
    today = Date.utc_today()

    from(c in CheckIn,
      where: c.user_id == ^scope.user.id,
      where: c.check_in_date == ^today,
      select: c.habit_id
    )
    |> Repo.all()
    |> MapSet.new()
  end

  defp current_week_range do
    today = Date.utc_today()
    monday = Date.add(today, -Date.day_of_week(today) + 1)
    sunday = Date.add(monday, 6)
    {monday, sunday}
  end
end
