defmodule Ecohabits.Habits do
  @moduledoc """
  Contexto de gestao de habitos sustentaveis.
  """

  import Ecto.Query, warn: false

  alias Ecohabits.Habits.Habit
  alias Ecohabits.Repo

  def list_habits(_scope, opts \\ []) do
    category = Keyword.get(opts, :category)

    Habit
    |> maybe_filter_category(category)
    |> order_by([h], desc: h.inserted_at)
    |> preload(:user)
    |> Repo.all()
  end

  def list_habits_by_user(scope) do
    Habit
    |> where([h], h.user_id == ^scope.user.id)
    |> order_by([h], desc: h.inserted_at)
    |> Repo.all()
  end

  def get_habit!(_scope, id) do
    Repo.get!(Habit, id)
  end

  def create_habit(scope, attrs) do
    %Habit{user_id: scope.user.id}
    |> Habit.changeset(attrs)
    |> Repo.insert()
  end

  def update_habit(scope, %Habit{} = habit, attrs) do
    if habit.user_id == scope.user.id do
      habit
      |> Habit.changeset(attrs)
      |> Repo.update()
    else
      {:error, :unauthorized}
    end
  end

  def delete_habit(scope, %Habit{} = habit) do
    if habit.user_id == scope.user.id do
      Repo.delete(habit)
    else
      {:error, :unauthorized}
    end
  end

  def change_habit(%Habit{} = habit, attrs \\ %{}) do
    Habit.changeset(habit, attrs)
  end

  def owned_by?(scope, %Habit{} = habit) do
    habit.user_id == scope.user.id
  end

  defp maybe_filter_category(query, nil), do: query

  defp maybe_filter_category(query, ""), do: query

  defp maybe_filter_category(query, category) do
    where(query, [h], h.category == ^category)
  end
end
