defmodule Ecohabits.Tracking.CheckIn do
  use Ecto.Schema
  import Ecto.Changeset

  alias Ecohabits.Accounts.User
  alias Ecohabits.Habits.Habit

  schema "check_ins" do
    field :check_in_date, :date

    belongs_to :user, User
    belongs_to :habit, Habit

    timestamps(type: :utc_datetime)
  end

  def changeset(check_in, attrs) do
    check_in
    |> cast(attrs, [:check_in_date, :habit_id])
    |> validate_required([:check_in_date, :habit_id])
    |> unique_constraint([:user_id, :habit_id, :check_in_date],
      message: "voce ja fez check-in neste habito hoje"
    )
  end
end
