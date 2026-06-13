#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Gera o PDF de ROTEIRO DE FALA para apresentacao do EcoHabits."""

from fpdf import FPDF
from pathlib import Path

OUTPUT = Path(__file__).parent / "Roteiro_Modulos_EcoHabits.pdf"
FONT = "/System/Library/Fonts/Supplemental/Arial.ttf"
FONT_B = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
FONT_I = "/System/Library/Fonts/Supplemental/Arial Italic.ttf"


class RoteiroPDF(FPDF):
    def __init__(self):
        super().__init__()
        self.add_font("Arial", "", FONT)
        self.add_font("Arial", "B", FONT_B)
        self.add_font("Arial", "I", FONT_I)
        self.set_auto_page_break(auto=True, margin=18)
        self.set_margins(18, 18, 18)

    def _space(self, h=15):
        if self.get_y() + h > self.page_break_trigger:
            self.add_page()
        self.set_x(self.l_margin)

    def footer(self):
        self.set_y(-14)
        self.set_font("Arial", "I", 8)
        self.set_text_color(130, 130, 130)
        self.cell(0, 8, f"EcoHabits - Roteiro de Fala | Pag. {self.page_no()}", align="C")

    def capa_titulo(self, text):
        self.set_font("Arial", "B", 24)
        self.set_text_color(4, 90, 55)
        self.cell(0, 12, text, align="C", new_x="LMARGIN", new_y="NEXT")

    def titulo_secao(self, text):
        self._space(20)
        self.set_font("Arial", "B", 16)
        self.set_text_color(4, 90, 55)
        self.multi_cell(self.epw, 8, text)
        self.ln(3)

    def subtitulo(self, text):
        self._space(15)
        self.set_font("Arial", "B", 12)
        self.set_text_color(30, 30, 30)
        self.multi_cell(self.epw, 7, text)
        self.ln(2)

    def instrucao(self, text):
        self._space(12)
        self.set_font("Arial", "I", 9)
        self.set_text_color(100, 60, 20)
        self.set_fill_color(255, 250, 240)
        self.multi_cell(self.epw, 5.5, text, fill=True)
        self.ln(2)

    def fala(self, text):
        """Texto que o integrante deve FALAR."""
        self._space(12)
        self.set_font("Arial", "", 10.5)
        self.set_text_color(20, 20, 20)
        self.multi_cell(self.epw, 6, text)
        self.ln(3)

    def acao(self, text):
        """Acao na tela enquanto fala."""
        self._space(10)
        self.set_font("Arial", "B", 9.5)
        self.set_text_color(0, 80, 140)
        self.multi_cell(self.epw, 5.5, f">> NA TELA: {text}")
        self.ln(1)

    def codigo_fala(self, text):
        self._space(12)
        self.set_font("Arial", "I", 9)
        self.set_text_color(60, 60, 60)
        self.set_fill_color(248, 248, 252)
        self.multi_cell(self.epw, 5, text, fill=True)
        self.ln(2)

    def pausa(self):
        self._space(8)
        self.set_font("Arial", "I", 9)
        self.set_text_color(150, 150, 150)
        self.cell(self.epw, 5, "---", align="C", new_x="LMARGIN", new_y="NEXT")
        self.ln(4)


def build():
    pdf = RoteiroPDF()

    # ===================== CAPA =====================
    pdf.add_page()
    pdf.ln(30)
    pdf.capa_titulo("EcoHabits")
    pdf.ln(5)
    pdf.set_font("Arial", "", 14)
    pdf.set_text_color(50, 50, 50)
    pdf.cell(0, 9, "Roteiro de Fala para Apresentacao", align="C", new_x="LMARGIN", new_y="NEXT")
    pdf.cell(0, 9, "Trabalho Final - Programacao Funcional", align="C", new_x="LMARGIN", new_y="NEXT")
    pdf.ln(12)
    pdf.set_font("Arial", "", 10)
    pdf.multi_cell(
        0, 6,
        "Este documento e um ROTEIRO DE FALA. Cada bloco com texto normal e o que voce deve "
        "DIZER ao professor durante o video. Os blocos azuis (>> NA TELA) indicam o que fazer "
        "na aplicacao ou no codigo enquanto fala.\n\n"
        "Leia com naturalidade. Nao decore palavra por palavra - entenda e explique com suas palavras.",
        align="C",
    )
    pdf.ln(15)
    pdf.set_font("Arial", "B", 10)
    pdf.cell(0, 7, "Tempo total do video: ate 30 minutos", align="C", new_x="LMARGIN", new_y="NEXT")
    pdf.set_font("Arial", "", 9)
    pdf.cell(0, 7, "~2 min introducao | ~8 min por integrante | ~4 min requisitos tecnicos", align="C")

    # ===================== INTRO GRUPO =====================
    pdf.add_page()
    pdf.titulo_secao("PARTE 1 - Introducao do Grupo (~2 minutos)")
    pdf.instrucao("Quem fala: qualquer integrante ou os tres em sequencia. App rodando em localhost:4000.")

    pdf.subtitulo("Abertura")
    pdf.fala(
        "Ola, professor. Somos o grupo responsavel pelo EcoHabits, uma aplicacao web colaborativa "
        "desenvolvida com Elixir e o framework Phoenix, usando LiveView para a interface interativa, "
        "Ecto para acesso ao banco de dados PostgreSQL, e Phoenix PubSub para atualizacoes em tempo real."
    )
    pdf.fala(
        "A proposta do EcoHabits e registrar habitos sustentaveis no dia a dia - como economizar agua, "
        "usar transporte ativo, separar reciclaveis - e acumular pontos por cada pratica. Os usuarios "
        "tambem podem acompanhar o engajamento de toda a comunidade em um feed que atualiza ao vivo."
    )
    pdf.fala(
        "Dividimos o trabalho em tres modulos. O Integrante 1 implementou autenticacao e perfil. "
        "O Integrante 2 implementou a gestao de habitos. O Integrante 3 implementou check-ins, "
        "dashboard e o feed comunitario. Cada um vai demonstrar sua parte com a aplicacao rodando "
        "e explicar o codigo por tras de cada funcionalidade."
    )

    pdf.subtitulo("Mostrar a pagina inicial")
    pdf.acao("Abrir http://localhost:4000 - pagina inicial do EcoHabits")
    pdf.fala(
        "Esta e a pagina inicial da aplicacao. Aqui o usuario pode se cadastrar ou fazer login. "
        "Se ja estiver autenticado, aparecem atalhos para o dashboard e para a comunidade. "
        "A interface foi construida com templates HEEx e estilizada com Tailwind CSS."
    )
    pdf.pausa()

    # ===================== MODULO A =====================
    pdf.add_page()
    pdf.titulo_secao("PARTE 2 - Integrante 1: Modulo A (~8 minutos)")
    pdf.instrucao(
        "Responsavel: Integrante 1 | Requisitos: RF01, RF02, RF03 | "
        "Tecnicos: RT03 (phx.gen.auth), RT06 (changesets)"
    )

    pdf.subtitulo("2.1 Apresentacao do modulo")
    pdf.fala(
        "Eu sou [DIZER SEU NOME] e fui responsavel pelo Modulo A: Autenticacao e Perfil. "
        "Implementei o cadastro de usuarios com nome, email e senha, o login e logout com "
        "sessao persistente, e a pagina de perfil onde o usuario edita a bio e ve sua pontuacao total."
    )
    pdf.fala(
        "Para a autenticacao, usamos o comando mix phx.gen.auth, que e um dos requisitos tecnicos "
        "obrigatorios do trabalho. Esse comando gera toda a estrutura base de autenticacao do Phoenix, "
        "e nos estendemos para incluir o campo nome no cadastro e a pagina de perfil."
    )

    pdf.subtitulo("2.2 RF01 - Cadastro de usuario")
    pdf.acao("Clicar em 'Cadastrar' ou ir para /users/register")
    pdf.fala(
        "Aqui temos a tela de cadastro. O requisito RF01 pede registro com nome, email e senha. "
        "Essa pagina e uma LiveView, ou seja, e interativa sem precisar recarregar o navegador inteiro. "
        "Quando o usuario digita, o servidor valida os dados em tempo real."
    )
    pdf.acao("Digitar um email invalido, sem arroba, e mostrar a mensagem de erro aparecendo")
    pdf.fala(
        "Veja que ao digitar um email invalido, a mensagem de erro aparece na hora. Isso acontece "
        "porque o formulario dispara um evento phx-change para o servidor, que roda o changeset "
        "de validacao e devolve os erros. Isso atende o requisito tecnico RT06, que exige "
        "validacoes com Ecto Changesets."
    )
    pdf.acao("Preencher nome, email e senha validos e clicar em 'Criar conta'")
    pdf.fala(
        "Agora vou criar uma conta valida. Quando clico em criar, o LiveView chama a funcao "
        "Accounts.register_user, que passa os dados pelo registration_changeset. Esse changeset "
        "valida que o nome tem entre 2 e 100 caracteres, que o email tem formato correto e e unico "
        "no banco, que a senha tem no minimo 12 caracteres e que a confirmacao de senha confere."
    )
    pdf.fala(
        "Um ponto importante de seguranca: a senha nunca e salva em texto puro no banco. "
        "O changeset transforma a senha em um hash usando o algoritmo Bcrypt antes de inserir. "
        "No banco fica apenas o hashed_password. Se alguem invadir o banco, nao consegue ler as senhas."
    )
    pdf.acao("Mostrar que redirecionou para a tela de login com mensagem de sucesso")
    pdf.fala(
        "Apos o cadastro, o sistema redireciona para o login. O usuario precisa entrar com "
        "email e senha para acessar as areas protegidas da aplicacao."
    )
    pdf.pausa()

    pdf.subtitulo("2.3 RF02 - Login, logout e sessao persistente")
    pdf.acao("Na tela de login, preencher email e senha. Marcar 'Log in and stay logged in'")
    pdf.fala(
        "Esta e a tela de login, que atende o RF02. O usuario informa email e senha. "
        "Se marcar a opcao de permanecer logado, o sistema grava um cookie assinado no navegador "
        "que dura 14 dias. Isso e a sessao persistente exigida pelo requisito."
    )
    pdf.acao("Clicar em entrar. Mostrar que esta logado (nome aparece no menu)")
    pdf.fala(
        "Ao fazer login, o UserSessionController recebe o email e a senha, busca o usuario no banco "
        "e verifica a senha com Bcrypt.verify_pass. Se estiver correto, o UserAuth.log_in_user "
        "gera um token de sessao, salva na tabela users_tokens e coloca na sessao HTTP do navegador."
    )
    pdf.acao("Fechar o navegador completamente. Reabrir e acessar localhost:4000")
    pdf.fala(
        "Vou fechar o navegador e abrir de novo para demonstrar a sessao persistente. "
        "Veja que continuo logado sem precisar digitar email e senha novamente. "
        "Isso acontece porque o plug fetch_current_scope_for_user le o cookie remember_me, "
        "busca o token no banco e restaura o usuario logado em toda requisicao."
    )
    pdf.acao("Clicar em 'Sair' no menu")
    pdf.fala(
        "Ao clicar em sair, o logout apaga o token de sessao do banco de dados, limpa a sessao "
        "HTTP e remove o cookie. Isso garante que ninguem mais consiga usar aquela sessao. "
        "Tambem desconecta qualquer LiveView aberta por seguranca."
    )
    pdf.acao("Fazer login novamente para continuar a demonstracao")
    pdf.pausa()

    pdf.subtitulo("2.4 RF03 - Pagina de perfil")
    pdf.acao("Clicar em 'Perfil' no menu ou ir para /profile")
    pdf.fala(
        "Esta e a pagina de perfil, que atende o RF03. Aqui o usuario ve o nome que cadastrou, "
        "o email da conta, a pontuacao total acumulada em todos os check-ins, e pode editar a bio."
    )
    pdf.fala(
        "A pontuacao total nao fica armazenada em um campo fixo. Ela e calculada dinamicamente "
        "somando os pontos de todos os habitos que o usuario ja praticou. Isso e feito com uma "
        "query Ecto que faz JOIN entre check_ins e habits e soma os pontos."
    )
    pdf.acao("Editar a bio, escrever algo como 'Apaixonado por habitos sustentaveis' e clicar Salvar")
    pdf.fala(
        "Vou editar minha bio e salvar. O profile_changeset valida que a bio tem no maximo "
        "500 caracteres. Se estiver valido, o Accounts.update_user_profile atualiza o registro "
        "no banco e a pagina mostra a mensagem de sucesso sem recarregar."
    )
    pdf.pausa()

    pdf.subtitulo("2.5 Explicacao do codigo (abrir o editor)")
    pdf.acao("Abrir o arquivo lib/ecohabits/accounts/user.ex")
    pdf.fala(
        "Agora vou mostrar o codigo por tras dessas funcionalidades. Este arquivo define o schema "
        "do usuario e os changesets. O registration_changeset e o pipeline de validacao do cadastro: "
        "primeiro o cast extrai so os campos permitidos, depois validate_required garante que nome, "
        "email e senha foram preenchidos, validate_email verifica formato e unicidade, e por fim "
        "maybe_hash_password transforma a senha em hash Bcrypt."
    )
    pdf.acao("Abrir lib/ecohabits_web/user_auth.ex")
    pdf.fala(
        "No user_auth.ex esta toda a logica de sessao. A funcao log_in_user cria o token e grava "
        "na sessao. A fetch_current_scope_for_user e um plug que roda em toda requisicao HTTP "
        "para identificar quem esta logado. E o on_mount :require_authenticated faz a mesma "
        "verificacao para as LiveViews via WebSocket."
    )
    pdf.acao("Abrir lib/ecohabits_web/router.ex e apontar a rota /profile")
    pdf.fala(
        "No router, a rota /profile esta dentro de um live_session autenticado, protegido pelo "
        "plug require_authenticated_user. Se alguem tentar acessar sem estar logado, e redirecionado "
        "para o login automaticamente."
    )
    pdf.subtitulo("2.6 Encerramento do Modulo A")
    pdf.fala(
        "Para resumir meu modulo: implementei o RF01 com cadastro de nome, email e senha usando "
        "phx.gen.auth estendido, o RF02 com login, logout e sessao persistente via cookie, e o RF03 "
        "com a pagina de perfil mostrando nome, bio editavel e pontuacao total. "
        "As validacoes usam Ecto Changesets conforme o RT06."
    )
    pdf.pausa()

    # ===================== MODULO B =====================
    pdf.add_page()
    pdf.titulo_secao("PARTE 3 - Integrante 2: Modulo B (~8 minutos)")
    pdf.instrucao(
        "Responsavel: Integrante 2 | Requisitos: RF04, RF05, RF06 | "
        "Tecnicos: RT04 (HEEx+Tailwind), RT06, RT07 (router)"
    )

    pdf.subtitulo("3.1 Apresentacao do modulo")
    pdf.fala(
        "Eu sou [DIZER SEU NOME] e fui responsavel pelo Modulo B: Gestao de Habitos. "
        "Implementei o cadastro de habitos sustentaveis com nome, descricao, categoria e pontos, "
        "a listagem com filtro por categoria, e a edicao e remocao restrita ao criador do habito."
    )

    pdf.subtitulo("3.2 RF05 - Listagem e filtro")
    pdf.acao("Estar logado. Clicar em 'Habitos' no menu ou ir para /habits")
    pdf.fala(
        "Esta e a listagem de habitos, que atende o RF05. Aqui aparecem todos os habitos "
        "cadastrados pela comunidade, nao apenas os meus. Cada card mostra o nome, a descricao, "
        "a categoria, quantos pontos vale, e quem foi o criador."
    )
    pdf.acao("No filtro de categoria, selecionar 'Transporte'")
    pdf.fala(
        "O requisito pede filtro por categoria. Quando eu mudo o select, o LiveView recebe "
        "um evento phx-change sem recarregar a pagina. O handle_event chama Habits.list_habits "
        "passando a categoria selecionada, que adiciona um WHERE na query Ecto, e a lista "
        "atualiza na tela mostrando so os habitos daquela categoria."
    )
    pdf.acao("Voltar o filtro para 'Todas as categorias'")
    pdf.pausa()

    pdf.subtitulo("3.3 RF04 - Cadastro de habito")
    pdf.acao("Clicar em 'Novo habito' ou ir para /habits/new")
    pdf.fala(
        "Agora vou cadastrar um novo habito, atendendo o RF04. O formulario pede quatro campos: "
        "nome, descricao, categoria e pontos. As categorias sao fixas: alimentacao, transporte, "
        "energia, agua e residuos, conforme especificado no trabalho."
    )
    pdf.acao("Tentar salvar com campos vazios - mostrar erros de validacao")
    pdf.fala(
        "Se eu tentar salvar vazio, o changeset rejeita e mostra os erros. O Habit.changeset "
        "valida que todos os campos sao obrigatorios, que o nome tem entre 2 e 100 caracteres, "
        "que a descricao tem no minimo 5 caracteres, que a categoria esta na lista permitida, "
        "e que os pontos sao um numero entre 1 e 100. Isso e o RT06 em acao."
    )
    pdf.acao("Preencher: Nome='Ir de bicicleta', Descricao='Usar bicicleta em vez de carro', Categoria=Transporte, Pontos=10. Salvar.")
    pdf.fala(
        "Vou preencher com dados validos e salvar. Um detalhe de seguranca importante: o dono "
        "do habito, o user_id, nao vem do formulario. Ele e definido no servidor a partir do "
        "usuario logado, o current_scope. Assim ninguem consegue criar um habito em nome de outra pessoa."
    )
    pdf.acao("Mostrar que voltou para /habits e o novo habito aparece na lista")
    pdf.fala(
        "O habito foi criado e aparece na listagem. A navegacao entre as paginas de listagem, "
        "criacao e edicao e feita pelo router do Phoenix com rotas LiveView, atendendo o RT07."
    )
    pdf.pausa()

    pdf.subtitulo("3.4 RF06 - Editar e remover apenas habitos proprios")
    pdf.acao("No habito que voce criou, mostrar os botoes 'Editar' e 'Remover'")
    pdf.fala(
        "Repare que no habito que eu criei aparecem os botoes Editar e Remover. Isso porque "
        "a funcao owned_by? compara o user_id do habito com o id do usuario logado. "
        "So o criador ve esses botoes."
    )
    pdf.acao("Clicar em Editar, mudar a descricao e salvar")
    pdf.fala(
        "Vou editar a descricao. No backend, a funcao update_habit tambem verifica se eu sou "
        "o dono antes de atualizar. A interface esconde o botao, mas a verificacao no servidor "
        "e o que realmente garante a seguranca."
    )
    pdf.acao("Fazer logout. Logar com outro usuario (ex: bruno@ecohabits.com / senha123456789). Ir para /habits")
    pdf.fala(
        "Agora vou logar com outro usuario para demonstrar a restricao do RF06. "
        "Veja que o habito que a Ana criou ainda aparece na listagem - todos podem ver - "
        "mas os botoes Editar e Remover NAO aparecem, porque o Bruno nao e o criador."
    )
    pdf.acao("Voltar ao usuario dono do habito. Clicar em Remover e confirmar")
    pdf.fala(
        "Voltando ao usuario dono, posso remover o habito. A funcao delete_habit verifica "
        "ownership no servidor e so entao executa o Repo.delete."
    )
    pdf.pausa()

    pdf.subtitulo("3.5 Explicacao do codigo")
    pdf.acao("Abrir lib/ecohabits/habits/habit.ex")
    pdf.fala(
        "Este arquivo define o schema Habit e o changeset com todas as validacoes. "
        "A lista @categories define as categorias permitidas, e o validate_inclusion "
        "garante que nenhuma categoria invalida entre no banco, mesmo que alguem manipule o HTML."
    )
    pdf.acao("Abrir lib/ecohabits/habits.ex - mostrar create_habit e owned_by?")
    pdf.fala(
        "No contexto Habits, o create_habit monta o struct com user_id vindo do scope, "
        "nao do formulario. E o owned_by? e usado tanto no template para mostrar botoes "
        "quanto no update_habit e delete_habit para bloquear no servidor."
    )
    pdf.subtitulo("3.6 Encerramento do Modulo B")
    pdf.fala(
        "Resumindo: implementei o RF04 com cadastro completo de habitos e validacoes no changeset, "
        "o RF05 com listagem de toda a comunidade e filtro por categoria via LiveView, "
        "e o RF06 com edicao e remocao restrita ao criador. "
        "A interface usa HEEx com Tailwind CSS, RT04, e as rotas estao organizadas no router, RT07."
    )
    pdf.pausa()

    # ===================== MODULO C =====================
    pdf.add_page()
    pdf.titulo_secao("PARTE 4 - Integrante 3: Modulo C (~8 minutos)")
    pdf.instrucao(
        "Responsavel: Integrante 3 | Requisitos: RF07, RF08, RF09 | "
        "Tecnicos: RT05 (PubSub), RT07 | ENSAIAR DEMO COM 2 ABAS!"
    )

    pdf.subtitulo("4.1 Apresentacao do modulo")
    pdf.fala(
        "Eu sou [DIZER SEU NOME] e fui responsavel pelo Modulo C: Registro e Acompanhamento. "
        "Implementei o check-in diario de habitos, o dashboard pessoal com historico e pontuacao, "
        "e o feed comunitario que atualiza em tempo real usando Phoenix PubSub."
    )

    pdf.subtitulo("4.2 RF08 - Dashboard pessoal")
    pdf.acao("Clicar em 'Dashboard' no menu ou ir para /dashboard")
    pdf.fala(
        "Este e o dashboard pessoal do RF08. No topo, mostro a pontuacao da semana atual e a "
        "pontuacao total acumulada. A pontuacao da semana soma os pontos de segunda a domingo. "
        "A total soma todos os check-ins que o usuario ja fez desde que entrou na plataforma."
    )
    pdf.fala(
        "Essas pontuacoes nao ficam salvas em um campo fixo no banco. Sao calculadas na hora "
        "com queries Ecto que fazem JOIN entre check_ins e habits e somam os pontos. "
        "Isso e uma abordagem funcional: o valor e derivado dos dados, nao duplicado."
    )
    pdf.acao("Rolar a pagina e mostrar a secao 'Historico de check-ins'")
    pdf.fala(
        "Mais abaixo tem o historico completo de check-ins do usuario, ordenado do mais recente "
        "para o mais antigo, mostrando qual habito praticou, em qual data, e quantos pontos ganhou."
    )
    pdf.pausa()

    pdf.subtitulo("4.3 RF07 - Check-in diario")
    pdf.acao("Na secao 'Check-in de hoje', clicar em 'Fazer check-in' em um habito")
    pdf.fala(
        "Agora o RF07: check-in diario. Cada habito tem um botao para registrar que pratiquei "
        "hoje. Quando clico, o DashboardLive dispara o evento check_in, que chama "
        "Tracking.create_check_in no contexto."
    )
    pdf.fala(
        "Essa funcao pega a data de hoje no servidor - nao no navegador, para o usuario nao "
        "poder falsificar - verifica se ja existe check-in para esse habito hoje, e se nao existir, "
        "insere o registro no banco e atualiza a pontuacao e o historico na tela."
    )
    pdf.acao("Mostrar que o botao mudou para 'Feito hoje' e a pontuacao aumentou")
    pdf.fala(
        "Veja que o botao mudou para 'Feito hoje' e a pontuacao subiu. O sistema ja sabe "
        "que fiz check-in neste habito hoje."
    )
    pdf.acao("Clicar novamente no mesmo habito ou tentar fazer check-in duplicado")
    pdf.fala(
        "Se eu tentar fazer check-in de novo no mesmo habito hoje, o sistema bloqueia e mostra "
        "a mensagem de erro. Isso e garantido em duas camadas: na aplicacao, a funcao "
        "checked_in_today? verifica antes de inserir, e no banco de dados, existe um indice "
        "unico em user_id, habit_id e check_in_date que impede duplicata mesmo em caso de falha na aplicacao."
    )
    pdf.pausa()

    pdf.subtitulo("4.4 RF09 + RT05 - Feed comunitario em tempo real")
    pdf.instrucao(
        "IMPORTANTE: antes de gravar, abra duas abas do navegador. "
        "Aba 1: logada como ana@ecohabits.com. Aba 2: logada como bruno@ecohabits.com."
    )
    pdf.acao("Aba 1: ir para /dashboard. Aba 2: ir para /community")
    pdf.fala(
        "Agora a parte mais importante do meu modulo: o feed comunitario em tempo real. "
        "Tenho duas abas abertas com usuarios diferentes. Na aba do Bruno, estou na pagina "
        "Comunidade, que mostra os check-ins recentes de todos os usuarios."
    )
    pdf.acao("Aba 1 (Ana): fazer check-in em um habito no /dashboard")
    pdf.fala(
        "Vou fazer um check-in na aba da Ana, sem tocar na aba do Bruno."
    )
    pdf.acao("Aba 2 (Bruno): mostrar que o check-in da Ana APARECEU no feed sem recarregar")
    pdf.fala(
        "Olhem a aba do Bruno. O check-in da Ana apareceu instantaneamente no topo do feed, "
        "sem eu ter recarregado a pagina. Isso e o RF09 e o requisito tecnico RT05: "
        "atualizacao em tempo real com Phoenix PubSub."
    )
    pdf.fala(
        "Vou explicar como funciona por tras. Quando a Ana faz check-in, o contexto Tracking "
        "insere no banco e depois chama broadcast_check_in, que publica uma mensagem no topico "
        "'community_feed' do PubSub. A LiveView do Bruno, que estava inscrita nesse topico "
        "desde que abriu a pagina, recebe a mensagem no handle_info e insere o novo item "
        "no topo da lista usando LiveView Streams."
    )
    pdf.fala(
        "A diferenca importante: handle_event responde a acoes do usuario, como clicar em um botao. "
        "handle_info responde a mensagens de outros processos, como o PubSub. "
        "Essa comunicacao entre processos e um conceito central da programacao funcional em Elixir."
    )
    pdf.pausa()

    pdf.subtitulo("4.5 Explicacao do codigo")
    pdf.acao("Abrir lib/ecohabits/tracking.ex - mostrar create_check_in e broadcast_check_in")
    pdf.fala(
        "No tracking.ex, o create_check_in usa a estrutura with do Elixir para encadear operacoes "
        "que podem falhar. Se o habito nao existir ou ja tiver check-in hoje, cai no else com erro. "
        "Se der certo, insere e chama broadcast_check_in que faz o PubSub.broadcast."
    )
    pdf.acao("Abrir lib/ecohabits_web/live/community_live.ex")
    pdf.fala(
        "No community_live.ex, o mount chama subscribe_feed quando o WebSocket conecta. "
        "O handle_info recebe a tupla {:new_check_in, check_in} e faz stream_insert "
        "para adicionar o item no DOM sem re-renderizar a lista inteira."
    )
    pdf.acao("Abrir a migration de check_ins - mostrar o unique_index")
    pdf.fala(
        "Na migration, o indice unico em user_id, habit_id e check_in_date garante no banco "
        "que o RF07 e respeitado independente do codigo da aplicacao."
    )
    pdf.subtitulo("4.6 Encerramento do Modulo C")
    pdf.fala(
        "Resumindo meu modulo: o RF07 impede check-in duplicado no mesmo dia, o RF08 mostra "
        "dashboard com historico e pontuacao semanal e total, e o RF09 exibe o feed comunitario "
        "atualizado em tempo real via PubSub, que e o RT05."
    )
    pdf.pausa()

    # ===================== REQUISITOS TECNICOS GRUPO =====================
    pdf.add_page()
    pdf.titulo_secao("PARTE 5 - Requisitos Tecnicos em Grupo (~4 minutos)")
    pdf.instrucao("Quem fala: os tres integrantes, cada um citando 2 ou 3 RTs.")

    pdf.subtitulo("RT01 - Phoenix LiveView")
    pdf.fala(
        "O RT01 exige Phoenix com LiveView. Todas as paginas interativas - cadastro, login, "
        "habitos, dashboard, comunidade - sao LiveViews. O usuario interage e o servidor "
        "processa o evento e atualiza a tela sem reload completo, via WebSocket."
    )

    pdf.subtitulo("RT02 - Ecto e PostgreSQL")
    pdf.acao("No terminal, rodar: mix ecto.migrations")
    pdf.fala(
        "O RT02 exige banco relacional com Ecto. Usamos PostgreSQL. As migrations criam as tabelas "
        "users, habits, check_ins e users_tokens, com foreign keys e indices. O Repo e a camada "
        "que traduz as operacoes Elixir em SQL."
    )

    pdf.subtitulo("RT03 - mix phx.gen.auth")
    pdf.fala(
        "O RT03 exige autenticacao gerada com mix phx.gen.auth. Rodamos esse comando no inicio "
        "do projeto e ele gerou toda a estrutura de users, tokens, user_auth e LiveViews de login. "
        "Estendemos com o campo name, bio e a pagina de perfil."
    )

    pdf.subtitulo("RT04 - HEEx e Tailwind CSS")
    pdf.acao("Abrir lib/ecohabits_web/components/layouts.ex rapidamente")
    pdf.fala(
        "O RT04 exige interface com HEEx e Tailwind. Todos os templates usam a sintaxe HEEx, "
        "que mistura HTML com Elixir. O Tailwind CSS estiliza os componentes com classes utilitarias, "
        "como voem no menu, nos cards de habitos e no dashboard."
    )

    pdf.subtitulo("RT05 - PubSub em tempo real")
    pdf.fala(
        "O RT05 ja foi demonstrado pelo Integrante 3 com as duas abas. O PubSub permite que "
        "processos diferentes se comuniquem. Um publica no topico, os inscritos recebem em tempo real."
    )

    pdf.subtitulo("RT06 - Changesets com validacoes")
    pdf.fala(
        "O RT06 aparece em todo o projeto. No cadastro validamos nome, email e senha. "
        "Nos habitos validamos campos obrigatorios, categorias e pontos. Nos check-ins temos "
        "unique_constraint para impedir duplicata. Changesets sao pipelines funcionais de validacao."
    )

    pdf.subtitulo("RT07 - Router com LiveViews")
    pdf.acao("Abrir lib/ecohabits_web/router.ex")
    pdf.fala(
        "O RT07 exige navegacao entre LiveViews pelo router. Temos rotas publicas de autenticacao, "
        "rotas autenticadas agrupadas em live_session, e cada funcionalidade tem sua rota: "
        "/profile, /habits, /dashboard, /community. O router tambem aplica os plugs de seguranca."
    )

    pdf.subtitulo("Encerramento final")
    pdf.fala(
        "Com isso concluimos a demonstracao do EcoHabits. Implementamos todos os requisitos "
        "funcionais dos tres modulos e todos os requisitos tecnicos RT01 a RT07. "
        "A aplicacao esta funcional, com validacoes, autenticacao, autorizacao e atualizacao "
        "em tempo real. Obrigado pela atencao."
    )

    # ===================== DICAS =====================
    pdf.add_page()
    pdf.titulo_secao("DICAS FINAIS - Leia antes de gravar")
    pdf.fala(
        "1. Fale olhando para a camera, nao so para a tela. O professor quer ver que VOCE entende."
    )
    pdf.fala(
        "2. Quando abrir codigo, nao precisa ler linha por linha. Explique a IDEIA da funcao."
    )
    pdf.fala(
        "3. Se travar, use a regra: 'Essa funcao recebe X, faz Y, e retorna Z'."
    )
    pdf.fala(
        "4. A demo do PubSub com 2 abas e o momento mais impressionante. Ensaie antes."
    )
    pdf.fala(
        "5. Antes de gravar: docker compose up -d, mix phx.server, mix run priv/repo/seeds.exs"
    )
    pdf.fala(
        "6. Usuarios de teste: ana@ecohabits.com e bruno@ecohabits.com | Senha: senha123456789"
    )
    pdf.fala(
        "7. Se o professor perguntar algo que voce nao sabe, diga honestamente e tente "
        "relacionar com o que voce implementou. Nao invente."
    )

    pdf.output(str(OUTPUT))
    print(f"PDF gerado: {OUTPUT} ({pdf.page_no()} paginas)")


if __name__ == "__main__":
    build()
