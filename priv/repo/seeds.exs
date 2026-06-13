# Script de seeds para EcoHabits
#
#     mix run priv/repo/seeds.exs

alias Ecohabits.{Accounts, Habits, Repo}
alias Ecohabits.Accounts.User

habits_data = [
  %{
    name: "Usar garrafa reutilizavel",
    description: "Evitar copos e garrafas descartaveis durante o dia.",
    category: "agua",
    points: 5
  },
  %{
    name: "Separar reciclaveis",
    description: "Separar papel, plastico e metal antes do descarte.",
    category: "residuos",
    points: 8
  },
  %{
    name: "Ir de bicicleta",
    description: "Usar bicicleta em vez de carro para deslocamentos curtos.",
    category: "transporte",
    points: 10
  },
  %{
    name: "Desligar luzes ao sair",
    description: "Apagar luzes de comodos que nao estao em uso.",
    category: "energia",
    points: 3
  },
  %{
    name: "Refeicao vegetariana",
    description: "Escolher uma refeicao sem carne no dia.",
    category: "alimentacao",
    points: 7
  }
]

seed_users = [
  %{name: "Ana Silva", email: "ana@ecohabits.com", password: "senha123456789"},
  %{name: "Bruno Costa", email: "bruno@ecohabits.com", password: "senha123456789"}
]

for attrs <- seed_users do
  case Repo.get_by(User, email: attrs.email) do
    nil ->
      {:ok, user} = Accounts.register_user(attrs)
      IO.puts("Usuario criado: #{user.email}")

    user ->
      IO.puts("Usuario ja existe: #{user.email}")
  end
end

ana = Accounts.get_user_by_email("ana@ecohabits.com")
bruno = Accounts.get_user_by_email("bruno@ecohabits.com")

for {user, habit_attrs} <- Enum.zip([ana, bruno], habits_data) do
  scope = Ecohabits.Accounts.Scope.for_user(user)

  unless Repo.get_by(Ecohabits.Habits.Habit, name: habit_attrs.name, user_id: user.id) do
    {:ok, habit} = Habits.create_habit(scope, habit_attrs)
    IO.puts("Habito criado: #{habit.name} (#{user.name})")
  end
end

IO.puts("\nSeeds concluidos!")
IO.puts("Usuarios de teste:")
IO.puts("  ana@ecohabits.com / senha123456789")
IO.puts("  bruno@ecohabits.com / senha123456789")
