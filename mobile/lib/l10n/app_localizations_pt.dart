// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Snow Village';

  @override
  String get tagline => 'Uma vila de inverno\nque você constrói com amigos';

  @override
  String get createVillage => 'Criar uma vila';

  @override
  String get openByLink => 'Abrir um link de convite';

  @override
  String get myVillages => 'Minhas vilas';

  @override
  String get noVillages =>
      'Nenhuma vila ainda. Crie uma ou abra o link de convite de um amigo.';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get createHeading => 'Dê um nome à sua vila';

  @override
  String get villageNameHint => 'ex.: Vila Floco de Neve';

  @override
  String get createCapacity => 'Até 6 amigos se mudam de graça.';

  @override
  String get createButton => 'Criar vila';

  @override
  String get creating => 'Criando…';

  @override
  String occupancy(int count, int capacity) {
    return '$count/$capacity';
  }

  @override
  String freeHouses(int count) {
    return 'Ainda cabem mais $count';
  }

  @override
  String get villageComplete => 'Vila completa';

  @override
  String get makeMyHouse => 'Criar minha casa';

  @override
  String get myHouse => 'Minha casa';

  @override
  String get invite => 'Convidar amigos';

  @override
  String get deleteVillage => 'Excluir vila';

  @override
  String get deleteConfirmTitle => 'Excluir esta vila?';

  @override
  String deleteConfirmBody(int count) {
    return 'Todas as casas ($count), fotos e recados serão excluídos para sempre.';
  }

  @override
  String get deleteButton => 'Excluir vila e todas as casas';

  @override
  String get loadFailed => 'Não foi possível carregar a vila';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get notFoundTitle => 'Vila não encontrada';

  @override
  String get notFoundBody => 'O link pode estar errado ou a vila foi excluída.';

  @override
  String claimTitle(int slot) {
    return 'Construir no terreno $slot';
  }

  @override
  String get firstHouseIntro =>
      'Sua vila está pronta! Vamos construir a primeira casa?';

  @override
  String get nickname => 'Apelido';

  @override
  String get nicknameHint => 'Um nome que seus amigos reconheçam';

  @override
  String get houseStyle => 'Tipo de casa';

  @override
  String get photo => 'Foto';

  @override
  String get optional => '(opcional)';

  @override
  String get choosePhoto => 'Escolher foto';

  @override
  String get changePhoto => 'Trocar foto';

  @override
  String get addPhoto => 'Adicionar foto';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get message => 'Recado';

  @override
  String get messageHint => 'Um recado para os vizinhos';

  @override
  String get visibilityNote =>
      'Seu apelido, recado e foto ficam visíveis para quem tiver o link desta vila.';

  @override
  String get submitHouse => 'Concluir minha casa';

  @override
  String get submitting => 'Construindo…';

  @override
  String moveToSlot(int slot) {
    return 'Mudar para o terreno vazio $slot';
  }

  @override
  String frameTitle(String name) {
    return 'A casinha de $name';
  }

  @override
  String get noMessage => 'Sem recado.';

  @override
  String joinedOn(String date) {
    return 'Mudou-se em $date';
  }

  @override
  String get report => 'Denunciar conteúdo impróprio';

  @override
  String get reported => 'Denúncia recebida. Vamos analisar.';

  @override
  String get removeMine => 'Desocupar minha casa';

  @override
  String get removeAsOwner => 'Desocupar (dono da vila)';

  @override
  String get removeConfirm =>
      'Desocupar esta casa? A foto e o recado serão excluídos.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get removeButton => 'Desocupar casa';

  @override
  String get photoLoadFailed => 'Não foi possível carregar a foto.';

  @override
  String get inviteTitle => 'Convidar amigos';

  @override
  String inviteBody(int count) {
    return 'Casas livres: $count.';
  }

  @override
  String get copyLink => 'Copiar link';

  @override
  String get linkCopied => 'Link de convite copiado.';

  @override
  String get shareLink => 'Compartilhar';

  @override
  String get inviteNote => 'Compartilhe só com quem você confia.';

  @override
  String shareText(String url) {
    return 'Construa uma casa na nossa vila de inverno! $url';
  }

  @override
  String litUp(String name) {
    return 'A casa de $name acendeu!';
  }

  @override
  String get photoFailedAfterClaim =>
      'Sua casa está pronta, mas a foto não foi enviada. Toque na sua casa para tentar de novo.';

  @override
  String get alreadyHaveHouse => 'Você já tem uma casa aqui.';

  @override
  String houseRemoved(String name) {
    return 'A casa de $name foi desocupada.';
  }

  @override
  String get openLinkTitle => 'Abrir um link de convite';

  @override
  String get openLinkHint => 'https://snow.mkideabox.com/v/?id=…';

  @override
  String get openButton => 'Abrir';

  @override
  String get linkInvalid => 'Confira o link de convite.';

  @override
  String get nameRequired => 'Digite um nome para a vila.';

  @override
  String get nameTooLong => 'Use até 20 caracteres.';

  @override
  String get nicknameRequired => 'Digite um apelido.';

  @override
  String get nicknameTooLong => 'Use até 10 caracteres.';

  @override
  String get messageTooLong => 'Use até 60 caracteres.';

  @override
  String get errRateLimited =>
      'Muitas solicitações. Tente de novo em instantes.';

  @override
  String get errNetwork =>
      'Você está offline. Verifique a conexão e tente de novo.';

  @override
  String get errForbidden => 'Você não tem permissão para fazer isso.';

  @override
  String get errPhotoTooLarge => 'A foto é grande demais.';

  @override
  String get errPhotoUnsupported => 'Formato de foto não suportado.';

  @override
  String get errNotFound => 'Não encontrado.';

  @override
  String get errServer => 'Algo deu errado. Tente de novo em instantes.';

  @override
  String get errSlotTaken =>
      'Alguém acabou de ocupar este terreno. Seu rascunho foi mantido — escolha outro terreno vazio.';

  @override
  String get errVillageFull =>
      'Todos os terrenos abertos estão ocupados. Amplie a vila ou crie uma nova.';

  @override
  String get errAlreadyJoined => 'Este aparelho já tem uma casa nesta vila.';

  @override
  String get errNoServer =>
      'Nenhum servidor configurado (versão de desenvolvimento).';

  @override
  String milestoneHint(int remaining, String reward) {
    return 'Mais $remaining amigo(s) para liberar “$reward” 🎁';
  }

  @override
  String get decorAurora => 'Céu com aurora';

  @override
  String get growBig => 'Ampliar a vila';

  @override
  String get useCredit => 'Usar um passe que você tem';

  @override
  String get upgradeWaiting => 'Confirmando sua compra…';

  @override
  String get purchasePendingApproval =>
      'Aguardando a aprovação do pagamento. Seu passe será adicionado automaticamente quando for aprovado.';

  @override
  String get purchaseWillArrive =>
      'Quando o pagamento for confirmado, seu passe será adicionado automaticamente. Você também pode tentar de novo.';

  @override
  String get purchasePassArrived =>
      'Seu pagamento foi aprovado e seu passe chegou. Use-o em Ampliar a vila.';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get restored => 'Compras restauradas.';

  @override
  String get purchasesUnavailable => 'Compras em breve';

  @override
  String get errNoCredit => 'Nenhum passe disponível.';

  @override
  String get errAlreadyBig => 'Esta vila já está no tamanho máximo (60 casas).';

  @override
  String get errPurchaseFailed => 'A compra não foi concluída. Tente de novo.';

  @override
  String get doorDirection => 'Direção da porta';

  @override
  String get dirFrontLeft => 'Frente esq.';

  @override
  String get dirFrontRight => 'Frente dir.';

  @override
  String get dirBackRight => 'Fundo dir.';

  @override
  String get dirBackLeft => 'Fundo esq.';

  @override
  String get dirTowardCentre => 'Para o centro';

  @override
  String districtOpened(String name) {
    return '3 novos terrenos abertos na $name!';
  }

  @override
  String lockedDistrict(String name) {
    return '$name (ainda fechada) · abra ampliando a vila';
  }

  @override
  String get pickDistrict => 'Qual rua abrir?';

  @override
  String get districtHalf => 'Meio aberta';

  @override
  String buyDistrict(String price) {
    return 'Ampliar por $price';
  }

  @override
  String maxVillage(int max) {
    return 'Tamanho máximo ($max)';
  }

  @override
  String get editLook => '🎨 Decorar';

  @override
  String get editLookMenu => 'Decorar (caminhos e enfeites)';

  @override
  String get pathStyleTitle => 'Caminho';

  @override
  String get pathDirt => 'Terra';

  @override
  String get pathStones => 'Pedras';

  @override
  String get pathBrick => 'Tijolo';

  @override
  String get pathSnow => 'Neve';

  @override
  String get lookHint => 'Arraste o anel sob um enfeite para movê-lo.';

  @override
  String get resetDecor => 'Redefinir enfeites';

  @override
  String get saveLook => 'Salvar';

  @override
  String get savingLook => 'Salvando…';

  @override
  String get lookSaved => 'Decoração da vila salva.';

  @override
  String itemsTitle(int count, int max) {
    return 'Itens $count/$max';
  }

  @override
  String get removeItem => '✕ Remover';

  @override
  String get itemsFull =>
      'Todos os itens foram colocados. Remova um para adicionar outro.';

  @override
  String get itemNoRoom => 'Sem espaço. Mova uma decoração para abrir espaço.';

  @override
  String get itemLamp => 'Poste de luz';

  @override
  String get itemBench => 'Banco';

  @override
  String get itemSled => 'Trenó';

  @override
  String get itemSnowmanLantern => 'Lanterna de boneco de neve';

  @override
  String get itemBush => 'Arbusto';

  @override
  String get itemSignpost => 'Placa';

  @override
  String get itemFir => 'Pinheiro pequeno';

  @override
  String get itemPines => 'Grupo de pinheiros';

  @override
  String get itemRock => 'Pedra';

  @override
  String get signIn => 'Entrar';

  @override
  String get continueWithGoogle => 'Continuar com Google';

  @override
  String get continueWithApple => 'Continuar com Apple';

  @override
  String get signOut => 'Sair';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteAccountTitle => 'Excluir sua conta?';

  @override
  String get deleteAccountBody =>
      'Suas vilas, casas e fotos serão todas excluídas. Não dá para desfazer.';

  @override
  String get deleteAccountButton => 'Excluir';

  @override
  String get accountDeleted => 'Sua conta foi excluída.';

  @override
  String get errSignIn => 'Não foi possível entrar. Tente novamente.';

  @override
  String get privateVillage => 'Vila privada';

  @override
  String get members => 'Membros';

  @override
  String get requestJoin => 'Pedir para entrar';

  @override
  String get joinPending => 'Aguardando aprovação';

  @override
  String get approve => 'Aprovar';

  @override
  String get decline => 'Recusar';

  @override
  String get removeMember => 'Remover';

  @override
  String get noMembers => 'Ninguém ainda';

  @override
  String get block => 'Bloquear';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get blockedHouse => 'Casa bloqueada';

  @override
  String get newVillageWithFriends => 'Criar uma nova vila com outros amigos';

  @override
  String newNeighbors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novos vizinhos se mudaram!',
      one: 'Um novo vizinho se mudou!',
    );
    return '$_temp0';
  }

  @override
  String get messagePrompt1 => 'Seu momento favorito do ano?';

  @override
  String get messagePrompt2 => 'Algo que você quer fazer junto no ano que vem?';

  @override
  String get messagePrompt3 => 'Uma coisa que te fez sorrir este ano?';

  @override
  String get giftsTitle => 'Presentes';

  @override
  String get giveGift => 'Deixar um presente nesta porta';

  @override
  String get giftSnowman => 'Boneco de neve';

  @override
  String get giftGift => 'Presente';

  @override
  String get giftCocoa => 'Chocolate';

  @override
  String get giftStar => 'Estrela';

  @override
  String giftSent(String name) {
    return 'Deixado na porta de $name!';
  }

  @override
  String get giftNeedHouse =>
      'Construa sua casa primeiro para deixar presentes para os vizinhos.';

  @override
  String get seatTitle => 'Guardar um lugar para um amigo';

  @override
  String get seatLead =>
      'Tem alguém que você quer muito aqui? Digite o nome para guardar um terreno vazio e criar um link só para essa pessoa.';

  @override
  String get seatName => 'Nome do amigo';

  @override
  String get seatNamePlaceholder => 'ex.: Céu';

  @override
  String get seatReserve => 'Guardar lugar';

  @override
  String get seatCopyLink => 'Copiar link';

  @override
  String get seatRelease => 'Liberar';

  @override
  String seatCopied(String name) {
    return 'Link de $name copiado. Envie para essa pessoa.';
  }

  @override
  String get seatNoFree => 'Não há terreno vazio para guardar.';

  @override
  String seatChip(String name) {
    return 'Lugar de $name';
  }

  @override
  String seatReservedFor(String name) {
    return 'Este terreno está guardado para $name. Escolha outro terreno vazio.';
  }

  @override
  String seatWelcome(String name) {
    return 'Guardamos um lugar para você, $name! Você pode mudar o nome.';
  }

  @override
  String get seatGone =>
      'O lugar guardado para você não existe mais. Construa em outro terreno vazio.';

  @override
  String get seatFailed =>
      'Não foi possível guardar o lugar. Tente de novo daqui a pouco.';

  @override
  String get seatSlotTaken =>
      'Outro amigo acabou de se mudar para esse terreno.';

  @override
  String seatShareText(String name) {
    return '$name, guardei um lugar para você na nossa vila de inverno ❄️ Vem construir sua casa!';
  }

  @override
  String get errSeatReserved =>
      'Este terreno está guardado para outro amigo. Escolha outro vazio.';

  @override
  String get weatherLight => 'Hoje caem alguns flocos na nossa vila ❄️';

  @override
  String get weatherSteady => 'Hoje a neve cai de mansinho na nossa vila ❄️';

  @override
  String get weatherHeavy =>
      'Hoje cai uma nevasca de flocos grandes na nossa vila ❄️';

  @override
  String get newsSince => 'Desde a sua última visita';

  @override
  String newsJoinedOne(String name) {
    return '$name se mudou';
  }

  @override
  String newsJoinedTwo(String a, String b) {
    return '$a e $b se mudaram';
  }

  @override
  String newsJoinedMany(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name e mais $count pessoas se mudaram',
      one: '$name e mais $count pessoa se mudaram',
    );
    return '$_temp0';
  }

  @override
  String newsGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presentes novos na sua porta',
      one: '$count presente novo na sua porta',
    );
    return '$_temp0';
  }

  @override
  String get seatWaitingToday => 'Guardado hoje';

  @override
  String seatWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ainda não veio · $count dias esperando',
      one: 'Ainda não veio · $count dia esperando',
    );
    return '$_temp0';
  }

  @override
  String get seatResend => 'Enviar de novo';

  @override
  String get eventSnow => 'Fazer nevar';

  @override
  String get eventNightOn => 'Noite profunda';

  @override
  String get eventNightOff => 'Voltar ao entardecer';

  @override
  String get eventBell => 'Tocar o sino';

  @override
  String get eventFireworks => 'Fogos de artifício';

  @override
  String get knockButton => 'Toc, toc';

  @override
  String get knockBubble => 'Toc, toc!';

  @override
  String get snowmanTitle => 'O boneco de neve da vila';

  @override
  String get snowmanLead =>
      'Cada morador pode rolar a bola de neve uma vez por dia. Quanto mais rola, maior fica, e ganha chapéu, nariz e cachecol.';

  @override
  String snowmanProgress(int count, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rolada $count vezes',
      one: 'Rolada $count vez',
    );
    return '$_temp0 · faltam $left para terminar';
  }

  @override
  String snowmanDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rolada $count vezes',
      one: 'Rolada $count vez',
    );
    return 'O boneco está pronto! ⛄ $_temp0 até agora';
  }

  @override
  String snowmanToday(String names) {
    return 'Rolaram hoje: $names';
  }

  @override
  String get snowmanNobodyToday => 'Ninguém rolou ainda hoje';

  @override
  String get snowmanRoll => 'Rolar a bola';

  @override
  String get snowmanRolled => 'Você já rolou hoje · Volte amanhã';

  @override
  String get snowmanNeedHouse => 'Mude-se para ajudar a rolar';

  @override
  String get snowmanFailed =>
      'Não foi possível rolar a bola. Tente de novo em instantes.';

  @override
  String snowmanMapLabel(int count) {
    return 'Boneco de neve (rolado $count vezes)';
  }

  @override
  String get coachCreate => 'Toque aqui para criar a sua vila';

  @override
  String get coachClaim => 'Toque aqui para construir sua casa na vila';

  @override
  String get coachInvite => 'Toque aqui para enviar o convite aos amigos';

  @override
  String get coachFrame => 'Toque na casa brilhante: foto e recado vão abrir';

  @override
  String get coachSkip => 'Pular';
}
