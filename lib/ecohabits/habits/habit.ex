defmodule Ecohabits.Habits.Habit do
  use Ecto.Schema
  import Ecto.Changeset

  alias Ecohabits.Accounts.User

  @categories ~w(alimentacao transporte energia agua residuos)

  schema "habits" do
    field :name, :string
    field :description, :string
    field :category, :string
    field :points, :integer, default: 1

    belongs_to :user, User

    timestamps(type: :utc_datetime)
  end

  def categories, do: @categories

  def category_labels do
    %{
      "alimentacao" => "Alimentacao",
      "transporte" => "Transporte",
      "energia" => "Energia",
      "agua" => "Agua",
      "residuos" => "Residuos"
    }
  end

  def changeset(habit, attrs) do
    habit
    |> cast(attrs, [:name, :description, :category, :points])
    |> validate_required([:name, :description, :category, :points])
    |> validate_length(:name, min: 2, max: 100)
    |> validate_length(:description, min: 5, max: 500)
    |> validate_inclusion(:category, @categories)
    |> validate_number(:points, greater_than: 0, less_than_or_equal_to: 100)
  end
end
