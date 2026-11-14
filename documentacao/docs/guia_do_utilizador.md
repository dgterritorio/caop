---
title:  CAOP - Manual de edição CAOP no QGIS
author:
- Alexandre Neto, Giovanni Manghi, Alexander Bruy (NaturalGIS)
date: 11 de Março de 2026
papersize: a4
documentclass: scrartcl
top-level-division: part
numbersections: true
geometry:
- top=2cm
- bottom=2.5cm
- left=1.5cm
- right=1.5cm
classoption:
- 10pt
subparagraph: yes
header-includes: |
    \usepackage{fancyhdr}
    \pagestyle{fancy}
    \fancyhead[RE,RO]{CAOP - Visualização e Edição em QGIS}
    \fancyhead[LO,LE]{NaturalGIS CC BY-SA 4.0}
block-headings: true
---

# Visualização e edição dos dados CAOP em QGIS

Para tornar a visualização e edição dos dados da CAOP de forma adequada e conveniente,
foram criados projectos QGIS para cada umas das regiões com Sistemas de Coordenadas de Referência diferentes:

* `projecto_caop_edicao_cont`
* `projecto_caop_edicao_ram`
* `projecto_caop_edicao_raa_oci`
* `projecto_caop_edicao_raa_cen_ori`

Os projectos estão guardados directamente na base de dados. Por uma questão de salvaguarda dos projectos, estes são *read-only* para os editores. Para efectuar alterações permanentes aos projectos é necessário usar-se o utilizador `administrador`.

Os passos de **Configuração da ligação à base de dados** e **Instalação do Plugin CAOP Tools** apenas necessitam de ser feito uma vez em cada máquina. Se ambos já foram executados no passado, pode avançar directamente para **Edição dos dados CAOP (Geral)**.

## Configuração da ligação à base de dados

Tanto os dados, como os projectos de edição preparados são guardados numa base de dados PostgreSQL/PostGIS. Por essa razão, para aceder aos mesmos através do QGIS, a primeira operação será estabelecer uma ligação à base de dados.

:::columns

 1. Abrir o QGIS
 
 2. Se não estiver visível, activar o painel **Navegador** no menu **Configurações** > **Paineis** > **Navegador**
 
 3. No painel **Navegador**, clicar com o botão direito do rato sobre o item **PostgreSQL** e escolher a opção **Nova ligação**
 
 4. Na janela **Criar nova ligação PostGIS**, preencher os seguintes campos:
 
    * **Nome:** `CAOP Produção` ou `CAOP Testes`
    * **Máquina:** `xxx.xxx.xx.xxx`
    * **Porta:** `xxxx`
    * **Base de dados:** `caop` ou `caop_testes`
 
    Adaptar a **Máquina** e **porta** aos dados disponibilizados pela informática.

 5. Ainda na janela **Criar nova ligação PostGIS**, na secção **Autenticação**, escolher o separador **Configurações** e clicar no botão **Criar nova configuração de autenticação**.
 
 6. Se exigido, escolha uma palavra-passe mestra. Esta será a única palavra-passe que terá de decorar quando precisar de aceder a projectos com necessidade de autenticação.

    ![Definir palavra-passe mestra](imagens/image-3.png)
 
 7. Na janela **Autenticação**, junto ao **Id** clicar no símbolo do cadeado e
    preencher o campo com `dgtprod`
 
 8. Ainda na janela **Autenticação**, preencher os seguintes campos e clicar em **Save**:

    * **Nome:** `Nome à escolha` (e.g. Credenciais CAOP)
    * `Basic authentication`
    * **Utilizador:** `Nome do utilizador PostgreSQL` (e.g. `user1`)
    * **Palavra-passe:** `Password do utilizador` (e.g. `pass1`)
 
    ![Gravar autenticação](imagens/image-4.png)

 9. De volta à janela **Criar nova ligação PostGIS**, clicar em **Testar ligação** para garantir que todos os dados de acesso estão correctos.

10. Garantir que pelo menos a opção **Permitir guardar e carregar projetos QGIS na base de dados** e clicar em **OK**

    ![Criar ligação PostGIS](imagens/image-5.png)

Se tudo tiver sido executado correctamente, no painel **Navegador** deverá ser possível visualizar a recém-criada ligação, clicando na mesma será possível visualizar o seu conteúdo.

![Visualizar conteúdo da ligação](imagens/image-6.png)

:::

## Instalação plugin CAOP Tools

Para auxiliar no processo de edição da CAOP e na geração dos conjuntos de dados finais, foi criado um plugin para QGIS com as seguintes funcionalidades:

* Pré-preenchimento do campo `motivo` nos campos editados
* Actualização dos conjuntos de dados finais no schema master, como base no estado actual da base de dados (trocos, centroides, etc...)
* Criar nova versão da CAOP
* Ferramenta de corte de troços CAOP

A instalação do plugin é feita através do arquivo Zip fornecido.

:::columns

1. Abrir o gestor de plugins em **Plugins** > **Gerir e instalar plugins...**
2. Escolher o separador **Instalar de um ZIP**
3. Clicar no campo **ZIP file** clicar no botão **...** (Navegar) e indique o caminho até ao ficheiro `caop_tools_x.x.x.zip` fornecido.
4. Clicar em **Instalar módulo**.
5. Fechar a janela dos **Plugins**

   ![Instalar plugin](imagens/image-7.png)

:::

## Edição dos dados CAOP (Geral)

### Abrir projecto de Edição

A edição dos dados CAOP é feita através de quatro projectos de edição preparados para QGIS, um por cada região para que se trabalhe sempre no sistema de coordenadas correcto.

Os projectos de edição estão guardados na base de dados, dentro do schema `public`. Para abrir um projecto seguimos os seguinte passos:

:::columns

1. Aceder ao painel **Navegador**
2. Expandir a ligação à base de dados criada de antemão
3. Expandir o schema `public`.
4. Fazer duplo-clique sobre o nome do projecto (e.g. `projecto_caop_edicao_cont`) ou simplesmente arrastando-o para a área do mapa.

   ![Abrir projecto por drag and drop](imagens/image-9.png)

:::

Os projectos de edição estão organizados por grupos da seguinte forma:

* **validação** - camadas de apoio à validação topológica dos dados.
* **base - editável** - camadas que habitualmente sofrem alterações no processos de actualização da CAOP
* **base - estável** - Camadas pertencentes ao modelo de dados CAOP, mas cuja edição é mais rara.
* **master outputs** - Camadas geradas pelos scripts de outputs para o estado actual da base de dados CAOP
* **dominios** - tabelas auxiliares com listas de valores
* **versioning** - tabelas de backup associados ao sistema de histórico
* **basemaps** - camadas auxiliares de contexto

![Organização do projecto](imagens/image-10.png)

:::columns

### Ligar Snapping

Sempre que se esteja a editar as geometrias da CAOP (em particular os troços) é importante garantir que a função de **snapping** está ligada. O snapping ajuda a garantir a coerência topológica entre os vários troços. Em QGIS, para ligar o snapping, seguimos os seguintes passos:

1. Se não estiver visível, ligar a barra de ferramentas **Snapping** em **Configurações** > **Barras de Ferramentas** > **Barra de Snapping**
2. Na barra de snapping, habilitar o snapping carregando no icon do iman.
3. Em termos de opções, no segundo botão da esquerda sugere-se o uso da **Camada activa** para apenas fazer snapping com elementos da camada `troco`. Caso se pretenda usar outras camadas como referência, sugere-se usar a opção **Configuração Avançada** e no botão **Editar Configuração Avançada** seleccionar apenas as camadas relevantes.
4. No terceiro botão da esquerda, deve-se usar só a opção **Vértices**

   ![Barra de snapping](imagens/image-11.png)

### Preencher o motivo

Na barra de Ferramentas **CAOP Tools** existe um campo de texto, onde se deve preencher o motivo da actual edição. Este texto é guardado automaticamente nos registos das tabelas, ajudando a descrever o histórico de cada registo. Este texto pode ser, por exemplo, idêntico à descrição da fonte que originou a alteração.

![Edição do motivo](imagens/image-12.png)

:::

## Execução de operações de edição comuns

### Alterar geometria de uma fronteira (troço)

Uma das edições mais comuns é a alteração de uma fronteira entre duas freguesias. Para isso, é preciso isolar a secção do troço a alterar do restante, alterar a geometria do troço isolado e atribuir uma nova fonte ao troço alterado.

Neste processo, deve-se usar a ferramentas de **Dividir elementos** específica do plugin CAOP Tools. A ferramenta tem três características que a distingue da ferramenta nativa do QGIS:

* Sempre que um troço é cortado, são sempre atribuidos novos identificadores aos troços resultantes.
* O campo **troco_parente** é preenchido com o identificador do troço original, permitindo-nos manter uma relação de histórico com os novos troços.
* As fontes associadas ao troço original são replicadas a todos os novos troços.

#### Resumo

1. Abrir o projecto QGIS
2. Editar a barra do motivo
3. Adicionar uma nova fonte
4. Adicionar ao projecto a camada temporaria com o novo troço
5. Cortar o(s) troço(s) antigo(s) na junção com o novo e eliminar a secção do troço desnecessário
6. Atribuir a nova fonte a todos os troços resultantes (o novo troço e todos os que foram cortados), mantendo as fontes antigas

#### Descrição passo a passo

:::columns

1. Seguindo as instruções mostradas acima, abrir o projecto QGIS correspondente à região em que se irá trabalhar (e.g. `projecto_caop_edicao_cont`).

2. Na toolbar **CAOP tools**, editar o campo **Motivo** com a descrição das alterações se vão fazer, por exemplo (e.g. `PDA Foros de Arrão`)

   ![Definição do motivo da edição](imagens/image-24.png)

3. Carregar o ficheiro de referência com o desenho do novo troço. Para isso, pode usar o file explorer do windows e arrastar para dentro do projecto o ficheiro (gpkg, shp, zip etc...).

4. No painel **camadas** arrastar a(s) nova(s) camada(s) de forma a garantir que está acima de todas as outras.

   ![Colocar camada de referência no topo das restantes](imagens/image-104.png "Colocar camada de referência no topo das restantes")
    
5. Ainda no painel **Camadas** clicar com o botão direito do rato na camada de referência e escolher a opção **Aproximar à camada** (Zoom to Layers), para aproximarmos o projecto à área de interesse.

   ![alt text](imagens/image-105.png)

6. Mantendo a nova camada de dados activa no painel **Camadas**, carregar no **F7** para abrir o painel **Estilo da camada**. Escolher um estilo bem visível e que se demarque das restantes camadas

   ![alt text](imagens/image-155.png)
 
7. No Painel **Camadas**, seleccionar a camada `Fonte` e ligar a edição da mesma.

   ![Ligar edição da camada Fontes](imagens/image-25.png)

8. Na **Barra de Digitalização**, clique no botão **Adicionar registo** para adicionar uma nova fonte.

   ![Adicionar registo](imagens/image-26.png)

9. Preencha o formulário a informação relativa à nova fonte e clique em Ok.

   ![Preencher formulário da nova fonte](imagens/image-156.png)

   **Tipo** - Tipo de fonte, geralmente um diploma
   **Descrição** - Colocar o número e ano do diploma
   **Data** - Data de publicação do diploma
   **Observações** - Colocar o título do diploma
   **Diploma_ref** - Colocar o link para a página do Diário da República referente ao diploma

10. Mantendo a camada `fonte` activa, na **Barra de Digitalização**, carregar no botão **Guardar as edições da camada**, para enviar para a base de dados a nova fonte. 

    ![alt text](imagens/image-106.png)

    **Nota**: Se o botão de gravação ficar cinzento, é sinal que a gravação foi um sucesso e a informação da nova fonte ficou gravada na base de dados.

11. No Painel **Camadas**, seleccionar agora a camada `Troço` e ligar a edição da mesma.

    ![alt text](imagens/image-29.png)
 
12. Com uma ferramenta de seleção (e.g. **Selecionar por área**), selecionar o(s) troço(s) a cortar. É possível adicionar novos troços à selecção carregando no **Shift** enquando se desenha um novo rectangulo. Este passo de preselecção não é totalmente obrigatório, mas ajuda a evitar cortes indesejados em outros troços na proximidade.

    ![Seleccionar troços a cortar](imagens/image.png)

    **NOTA: Antes dos próximos passos não esquecer de activar o Snapping!**

13. Na toolbar `CAOP tools`, activar a ferramenta de corte do CAOP Tools

    ![alt text](imagens/image-1.png)

14. Com a ferramenta de corte por cima do mapa, desenhar (clicando com o botão esquerdo do rato para adicionar vértices) uma linha que atravesse o(s) troço(s) no local (ou locais) onde se pretende cortar para isolar os segmentos do troço que irão ser alterados. Para terminar a linha clicar com o botão direito do rato. Sempre que possível, devemos cortar as linhas em vertices já existentes.

    ![alt text](imagens/image-2.png)

    **Nota 1:** Este passo pode ser feito através de vários cortes isolados.

    **Nota 2:** Ao desenhar, pode usar a tecla **Delete** para eliminar o último vértice introduzido, em caso de engano.

15. Usando novamente as ferramentas de seleção, seleccione APENAS o troço original a ser eliminado.

    ![alt text](imagens/image-8.png)

16. Garantindo que a camada `troço` continua activa, na **Barra de Digitalização**, carregar no botão **Eliminar seleccionado**.

    ![alt text](imagens/image-13.png)

17. No painel **Camada** seleccionar a camada de referência. Com uma ferramenta de seleção (e.g. **Selecionar por área**), selecionar o(s) elemento(s) de referência.

    ![alt text](imagens/image-27.png)

    **Nota**: Estes elementos devem ser tanto quanto possível únicos e não compostos por várias linhas segmentadas. Se este for o caso, sugere-se edição da camada e o uso da ferramenta **Juntar elementos selecionados**, disponível na **Barra de Digitalização avançada**. Essa barra pode ser activada eno menu **Ver > Barras de ferramenta > Barra de Digitalização avançada**

    ![Barra de digitalização avançada - Juntar elementos selecionados](imagens/image-34.png)

18. Na **Barra de Digitalização**, carregar no botão **Copiar Elementos**.

    ![alt text](imagens/image-28.png)

19. No painel **Camadas**, activar novamente a camada troço, e na barra de digitalização clicar  em **Colar Elementos**.

    ![alt text](imagens/image-38.png)

20. Preencher o formulário com os elementos referentes ao novo troço e carregar em **OK**.
    **ea_direita** e **ea_esquerda** serão preenchidos automaticamente. Também o **nivel_limite_admin** irá ser alterado automaticamente, pelo que nesta deve manter-se como NULL.
    
    ![alt text](imagens/image-30.png)

21. No painel de camada, desligar as camadas de referência para confirmar que o novo elemento foi colado para camada troço.

22. Muito provavelmente, os extremos dos troços originais cortados e o novo troço não serão totalmente coincidentes, pelo que será necessário garantir a conectividade dos mesmos. Para isso podemos usar a ferramenta de [Ferramenta de vertices](https://docs.qgis.org/latest/pt_PT/docs/user_manual/working_with_vector/editing_geometry_attributes.html#vertex-tool). Ainda com a camada `troço` activa, activar a ferramenta de vertices.

    ![alt text](imagens/image-40.png)

23. Fazer zoom até uma escala elevada na região onde dois troços se ligam. E clicar com o botão esqurdo do rato no vértice do novo troço para o agarrar.

![alt text](imagens/image-42.png)

24. Mover o rato para um pouco para o lado e voltar a clicar com o botão esquerdo para o largar.

![alt text](imagens/image-48.png)

25. Voltar a repetir o passo anterior, agora na direção contrária e aproveitando o snapping no troço original para o largar com precisão.

![alt text](imagens/image-63.png)

26. Mover todos os extremos dos novos troços de forma a garantir que estão devidamente conectados.

    **Nota:** Durante as sessões de treino, surgiu a dúvida de qual o troço deveria ser movido, se o novo, ou os originais. É importante ter em atenção a elevada escala, muito provavelmente estamos a falar de movimentações abaixo do milimetro e portanto sem impacto significativo. Aliás, o próprio processo de corte de uma linha recta e tendo em conta as limitações computacionais, já obrigou a uma minuscula movimentação do troço original.

27. Mantendo a camada `troço` activa, na **Barra de Digitalização**, carregar no botão **Guardar as edições da camada**, para enviar para a base de dados toda as alterações aos troços.

    ![alt text](imagens/image-106.png)

28. De seguida, vamos adicionar a fonte que criámos nos primeiros passos a **todos** os troços resultantes da alteração: o novo troço e todos os troços que foram cortados, incluindo as partes do troço original que não foram alteradas. As fontes antigas desses troços **nunca devem ser eliminadas**; a nova fonte é sempre acrescentada às existentes. Na **Barra de attributos** activar a ferramenta **Identificar elementos**.

    ![alt text](imagens/image-72.png)

29. Clicar sobre o troço. Irá aparecer um novo painel chamado **Identificar Resultados**. Na barra de ferramentas do painel, clicar em **Editar formulário do elemento**.

    ![alt text](imagens/image-94.png)

    **Nota:** Para evitar tantos passos no futuro, no painel de identificar resultado, podemos configurar a ferramenta identificar elementos para abrir automaticamente o formulário quando apenas um elemento é identificado.

    ![alt text](imagens/image-95.png)

30. No formulário do troço, seleccionar o separador `Fontes`. Aqui podemos ver todas as fontes que contribuíram para o desenho deste troço. No caso do novo troço ainda não existe nenhuma fonte associada; nos troços cortados aparecem as fontes do troço original, que devem ser mantidas. Clicar no botão **Adicionar elemento filho**.

    ![alt text](imagens/image-96.png) 

31. No formulário que abre, escrever no campo fonte_id as descrição do diploma (e.g. ´21/2024´). Escolher na lista a fonte correcta. Carregar em **OK**.

    ![alt text](imagens/image-97.png)

32. No formulário do troço, já deveremos ver a nova fonte. Podemos clicar em **Ok** para fechar o formulário.

    ![alt text](imagens/image-98.png)

32. Repetir os passos anteriores para todos os troços resultantes da alteração, nomeadamente todos aqueles que foram cortados, mantendo sempre as fontes antigas.

33. Só nos falta gravar as alterações na tabela `lig_troco_fonte`, que faz a ligação entre as fontes e os troços numa relação de N:M. No entanto, como eliminamos alguns elementos dos troços, teremos algumas linhas que não poderão ser gravadas e que terão de ser eliminadas. No painel **Camadas** clicar com o botão direito na camada lig_troco_fonte e selecionar o opção **Abrir tabela de atributos**.

    ![alt text](imagens/image-99.png)

34. Na **tabela de atributos** da camada `lig_troco_fonte`, no canto inferior esquerdo escolher a opção **Mostrar Elementos Novos e Editados** .

    ![alt text](imagens/image-100.png)

35. Como se poderá ver, existem linhas cujo **troco_id** está vazio. Tratam-se dos segmentos dos troços originais que tiveram de ser eliminados para dar lugar aos novos. Podemos seleccionar essas linhas e clicar no botão **Eliminar elementos seleccionados**, na barra de ferramentas da tabela de atributos.

    ![alt text](imagens/image-101.png)

36. Eliminadas as linhas, podemos gravar a camada, quer através do botão **gravar alterações** na tabela de atributos, como no botão análogo na **barra de digitalização**.

    ![alt text](imagens/image-102.png)

37. Para finalizar o processo, dever-se-á correr as ferramentas de validação para verificar a existência de problemas. Não existindo problemas podemos desactivar a edição de todas as camadas e limpar o campo motivo na barra do plugin.

:::

### Dividir uma união de freguesias (área administrativa) em dois ou mais

Outra tipo de edição comum é a divisão da área de uma união de freguesias (área administrativa) em duas (ou mais) novas freguesias, recuperando a organização administrativa que existia em 2012.

**NOTA: Durante este procedimento irá ser necessário usar novos códigos (dtmnfr) para as Entidades Administrativas (Freguesias) resultantes. A criação e gestão destes códigos é da inteira responsabilidade do Instituto Nacional de Estatística (INE).**

#### Resumo

* Editar o motivo
* Se necessário criar nova fonte que justifique a alteração
* Recuperar os centroides e entidades da versão 2012.1
* Recuperar os troços existentes da versão caop 2012.1
* Atribuir a nova fonte a todos os troços adicionados, cortados e que delimitam as novas freguesias, mantendo as fontes antigas
* Eliminar os centroides antigos que representavam a união das freguesias
* Eliminar a entidade administrativa da união das freguesias

#### Descrição passo a passo  

Para facilitar o processo, foram adicionadas aos projectos tabelas de referência com a CAOP 2012.1 para que se possa identificar os troços e centroides a recuperar. Foram também criadas duas ferramentas para ajudar a copiar os elementos de referência para a base de dados.

:::columns

**Editar o motivo e adicionar fonte**

01. Na toolbar `CAOP tools`, editar o campo **Motivo** com a descrição das alterações se vão fazer (e.g. `Reversão da União das freguesias de Aldeia do Bispo, Águas e Aldeia de João Pires`)

    ![alt Definição do motivo da edição](imagens/image-31.png)

00. No Painel **Camadas**, seleccionar a camada `Fontes` e ligar a edição da mesma.

    ![alt text](imagens/image-25.png)
 
00. Na **Barra de Digitalização**, clique no botão **Adicionar registo** para adicionar uma nova fonte.

    ![alt text](imagens/image-26.png)
 
00. Preencha o formulário a informação relativa à nova fonte e clique em Ok.

    ![alt text](imagens/image-32.png)

00. Mantendo a camada `fonte` activa, na **Barra de Digitalização**, carregar no botão **Guardar as edições da camada**, para enviar para a base de dados a nova fonte. 

    ![alt text](imagens/image-106.png)

    **Nota**: Se o botão de gravação ficar cinzento, é sinal que a gravação foi um sucesso e a informação da nova fonte ficou gravada na base de dados.

**Recuperar Centroides e Entidades de 2012**

O primeiro passo será recuperar as entidade e os centroides que em 2012 representavam as freguesias que foram unidas.

01. Usando as ferramentas de Navegação, ampliar à zona de interesse que incluem a união das freguesias (e.g. `União das freguesias de Aldeia do Bispo, Águas e Aldeia de João Pires (050713)`).

    ![alt text](imagens/image-33.png)

00. No Painel **Camadas**, expandir e activar o grupo `CAOP 2012.1 referência`.

00. Ainda no Painel **Camadas**, dentro desse grupo seleccionar a camada `caop_2012_1_cont_centroides_entidades` que reflecte a situação antes da agregação das freguesias em 2013.

    ![alt text](imagens/image-110.png)

00. Com uma ferramenta de seleção (e.g. **Selecionar por área**), selecionar os centroides a recuperar. É possível adicionar novos centroides à selecção carregando no **Shift** enquando se desenha um novo rectangulo.

    ![alt text](imagens/image-111.png)

00. Ainda com a camada seleccionada, no painel **Ferramentas de processamento**, expandir os **modelos de projecto** e clicar duas vezes na ferramenta `Copia Centroides (e Entidades) 2012.1` para a abrir.

    ![alt text](imagens/image-114.png)

00. Na ferramenta, garantir que a camada `caop_2012_1_cont_centroides_entidades` está seleccionada para o primeiro parâmetro, a ligação à base de dados é a desejada e carregar em **Executar** e depois.

    ![alt text](imagens/image-115.png)

00. Depois de fechar a ferramenta, e actualizar o ecrã (basta fazer um pouco de pan ou zoom), os centroides devem aparecer na camada centroide_ea (continente).

    ![alt text](imagens/image-116.png)

**Recuperar trocos de 2012**

De seguida, já podemos recuperar os troços que em 2012 delimitavam as freguesias unidas, usando um processo idêntico ao anterior. Como os troços adjacentes podem ter sido editados entretanto, também teremos de garantir a coerência topológica de todos os troços envolvidos.

01. No Painel **Camadas**, dentro do grupo `CAOP 2012.1 Referencia`, seleccionar a camada `caop_2012_1_cont_trocos` que reflecte a situação antes de agregação das freguesias em 2013.

    ![alt text](imagens/image-43.png)
 
00. Com uma ferramenta de seleção (e.g. **Selecionar por área**), selecionar o(s) troço(s) a recuperar. É possível adicionar novos troços à selecção carregando no **Shift** enquando se desenha um novo rectangulo.

    ![alt text](imagens/image-44.png)

00. Ainda com a camada seleccionada, no painel **Ferramentas de processamento**, expandir os **modelos de projecto** e clicar duas vezes na ferramenta `Copia Troço (e fontes) 2012.1` para a abrir.

    ![alt text](imagens/image-117.png)

00. Na ferramenta, garantir que a camada `caop_2012_1_cont_trocos` está seleccionada para o primeiro parâmetro, a ligação à base de dados é a desejada e carregar em **Executar** e depois.

    ![alt text](imagens/image-118.png)

00. Depois de fechar a ferramenta, e actualizar o ecrã (basta fazer um pouco de pan ou zoom), os troços devem aparecer na camada trocos (continente).

    ![alt text](imagens/image-119.png)

00. Adicionado(s) o(s) novo(s) troço(s) é necessário garantir que os troços adjacentes estão devidamente cortados e conectados nas intersecções. No Painel **Camadas**, seleccionar a camada `troco (Continente)` e ligar a edição da mesma.

    ![alt text](imagens/image-29.png)

00. Usando as ferramentas de navegação, aproximar o mapa de uma zona de intersecção entre um novo troço e os existentes. Nesta fase, pode ser conveniente desligar a camada de referencia dos troços de 2012.1.

00. Usando uma ferramenta de selecção (e.g. **Selecionar por área**), seleccionar o troço adjacente para verificar se está quebrado na intersecção. Se estiver, podemos saltar os próximo 3 passos.

    ![alt text](imagens/image-46.png)

00. Havendo necessidade de cortar troços existentes, mantendo o troço em questão selecionado, na toolbar `CAOP tools`, activar a ferramenta de corte do CAOP Tools. (ATENÇÃO: não usar a ferramenta de corte nativa do QGIS, caso contrário os novos troços irão perder a ligação às fontes)

    ![alt text](imagens/image-87.png)

00. Na barra de Snapping activar o snapping, garantindo que está activa na camada activa e que **edição topológica está desligada**.

    ![alt text](imagens/image-91.png)

00. Com a ferramenta de corte por cima do mapa, mantendo o troço a cortar seleccionado, desenhar (clicando com o botão esquerdo do rato para adicionar vértices) uma linha que atravesse o troço no local de intersecção com o novo troço. Para terminar a linha, clicar com o botão direito do rato. Sempre que possível, devemos cortar as linhas em vertices já existentes.

    ![alt text](imagens/image-92.png)

    **Nota** Ao desenhar, pode usar a tecla **Delete** para eliminar o último vértice introduzido, em caso de engano.

00. Muito provavelmente, os extremos dos troços originais (cortados ou não) e o novo troço não serão totalmente coincidentes, pelo que será necessário garantir a conectividade dos mesmos. Para isso podemos usar a ferramenta de [Ferramenta de vertices](https://docs.qgis.org/latest/pt_PT/docs/user_manual/working_with_vector/editing_geometry_attributes.html#vertex-tool). Ainda com a camada `troço` activa, activar a ferramenta de vertices.

    ![alt text](imagens/image-40.png)

00. Fazer zoom até uma escala elevada na região onde dois troços se intersectam. E clicar com o botão esquerdo do rato no vértice do novo troço para o agarrar. (se necessário, selecionar o elemento de antemão)

    ![alt text](imagens/image-107.png)

00. Mover o rato para um pouco para o lado e voltar a clicar com o botão esquerdo para o largar.

    ![alt text](imagens/image-108.png)

00. Voltar a repetir o passo anterior, agora na direção contrária e aproveitando o snapping no troço original para o largar com precisão.

    ![alt text](imagens/image-109.png)

    **Nota:** Durante as sessões de treino, surgiu a dúvida de qual o troço deveria ser movido, se o novo, ou os originais. É importante ter em atenção a elevada escala, muito provavelmente estamos a falar de movimentações abaixo do milimetro e portanto sem impacto significativo. Aliás, o próprio processo de corte de uma linha recta e tendo em conta as limitações computacionais, já obrigou a uma minúscula movimentação do troço original.

00. Repetir o(s) passo(s) anterior para todas as intersecções entre o(s) novo(s) troço(s) e troços existentes de forma a garantir que estão devidamente conectados.

00. Mantendo a camada `troço` activa, na **Barra de Digitalização**, carregar no botão **Guardar as edições da camada**, para enviar todas as alterações aos troços para a base de dados. 

    ![alt text](imagens/image-106.png)

    **Nota**: Se o botão de gravação ficar cinzento, é sinal que a gravação foi um sucesso.

**Eliminar centroides e entidades obsoletas**

É necessário eliminar o centroide e entidade que representava a união das freguesias agora extinta.

01. No Painel **Camadas**, seleccionar a camada `centroides_ea` e ligar a edição da mesma.

    ![alt text](imagens/image-74.png)

00. Usando uma qualquer ferramenta de selecção (e.g. **Selecionar por área**), seleccionar o centroide a eliminar e na **Barra de digitalização** clicar em **Eliminar seleccionados**.

    ![alt text](imagens/image-126.png)

00. No painel **Camadas**,na **barra de digitalização**, clicar no botão `Guardar as edições da camada`. Para enviar as alterações à camada centroides para a base de dados.

    ![alt text](imagens/image-106.png)

    Nesta fase, o processo de edição está quase completo, mas para conseguirmos eliminar a entidade administrativa obsoleta temos de garantir que não existem referências à mesma na camada dos troços, actualizando os campos ea_esquerda e ea_direita. A forma mais rápida será gerando os outputs.

01. Na barra de ferramentas **CAOP Ferramentas** clicar em **Actualizar outputs master**

    ![alt text](imagens/image-130.png)

00. Escolher a ligação à base de dados e a região a processar e carregar em **Executar**.

    ![alt text](imagens/image-131.png)

00. Convém inspeccionar o resultado. No painel das **Camadas** activar o grupo `master outputs` e verificar que os polígonos na camada áreas administrativas foram criados correctamente.
    
    **NOTA:** Se algum polígono não for gerado correctamente, poderá valer a pena correr as ferramentas de validação para ajudar a identificar e corrigir o problema.

00. Agora, já será possível eliminar a entidade administrativa obsoleta. No painel **Camadas**, clicar com o botão direito na camada `Entidades Administrativas` e escolher abrir tabela de atributos. 

    ![alt text](imagens/image-127.png)

00. No canto inferior esquerdo da tabela de atributos selecionar **Mostrar todos os elemento** > **Filtro de Campos** > **Nome**

    ![alt text](imagens/image-81.png)

00. Usando o campo de filtro, podemos começar a escrever por um termo a procurar (e.g. `Aldeia do Bispo`) e seleccionamos a união de freguesias correcta e carregamos em Enter.

    ![alt text](imagens/image-128.png)

00. Isto irá filtrar aos elementos que contenham esse nome. Depois podemos selecionar a linha correspondente à União de Freguesias, activar a edição e carregar em **Eliminar elementos selesccionado**.

    ![alt text](imagens/image-129.png)

00. No painel **Camadas**,na **barra de digitalização**, clicar no botão `Guardar alterações à camada`. Para enviar as alterações à camada entidades administrativas para a base de dados.

    ![alt text](imagens/image-106.png)

    Nota: Caso nesta fase surja um erro, é possível que nos tenhamos esquecido de eliminar e gravar algum centroide que ainda faz uso desta entidade administrativa.

**Adicionar fonte aos troços afectados**

De seguida, vamos adicionar a fonte que criámos nos primeiros passos a **todos** os troços: aos novos troços, aos troços recuperados de 2012, aos troços que foram cortados e a todos os troços que delimitam as novas freguesias. As fontes antigas desses troços **nunca devem ser eliminadas**; a nova fonte é sempre acrescentada às existentes.

01. Na **Barra de attributos** activar a ferramenta **Identificar elementos**.

    ![alt text](imagens/image-72.png)

00. Clicar sobre um dos troços afectados (e.g. troço recuperado de 2012). Irá aparecer um novo painel chamado **Identificar Resultados**. Na barra de ferramentas do painel, clicar em **Editar formulário do elemento**.

    ![alt text](imagens/image-107.png)

    **Nota:** Para evitar tantos passos no futuro, no painel de identificar resultado, podemos configurar a ferramenta identificar elementos para abrir automaticamente o formulário quando apenas um elemento é identificado.

    ![alt text](imagens/image-95.png)

00. No formulário do novo troço, seleccionar o separador `Fontes`. Aqui podemos ver todas as fontes que contribuiram para o desenho ou existência deste troço. Clicar no botão **Activar modo de edição para a camada filha** e depois no **Adicionar elemento filho**.

    ![alt text](imagens/image-121.png)

00. No formulário que abre, comece a escrever no campo fonte_id as descrição do diploma (e.g. `25-A/2025`). Escolher na lista a fonte correcta. Carregar em **OK**.

    ![alt text](imagens/image-122.png)

00. No formulário do troço, já deveremos ver a nova fonte. Podemos clicar em **Guardar alterações na camada filha** e depois em **Cancelar** para fechar o formulário.

    ![alt text](imagens/image-123.png)

00. Como no caso da divisão de freguesias todos os troços vão sofrer alterações, nem que seja aos atributos entidade direita e entidade esquerda, devemos repetir os passos anteriores para todos os troços que delimitam as novas freguesias, adicionando a nova fonte e mantendo as fontes antigas. Representadas na seguinte imagem todos os elementos seleccionados.

    ![alt text](imagens/image-124.png)

**Gerar outputs e validar**

Nesta fase, o processo está completo e podemos desactivar a edição de todas as camadas. Antes de darmos o processo por finalizado, devemos correr as ferramentas para gerar os novos polígonos e validar os resultados descritas em secções abaixo.

**Passo extra para o Euroboundaries**

Na produção dos outputs EuroBoundaries, os limites do país (linha de costa e fronteira com Espanha) não vêm da CAOP, mas da tabela `euroboundaries.ebm_trocos_fixos`, que já foi generalizada e não se pode alterar de forma significativa. Os troços da CAOP, depois de generalizados, são ajustados para terminar nos **extremos (pontos iniciais ou finais)** dos troços fixos mais próximos. Por isso, se um novo troço criado na divisão da união de freguesias terminar na costa ou na fronteira com Espanha, o troço fixo nesse local tem de ser cortado manualmente, para que exista um extremo onde o novo troço se possa "agarrar". Caso contrário, o novo troço será ligado ao extremo existente mais próximo, que pode estar a vários quilómetros, deformando os polígonos resultantes.

01. No painel **Navegador**, na ligação à base de dados CAOP, abrir o schema `euroboundaries` e arrastar a tabela `ebm_trocos_fixos` para o mapa.

00. Usando as ferramentas de navegação, ampliar até ao ponto onde o novo troço intersecta a costa ou a fronteira. Pode ser útil desactivar os troços de 3ª ordem para ser mais fácil visualizar os elemento da camada `ebm_trocos_fixos`.

00. No painel **Camadas**, seleccionar a camada `ebm_trocos_fixos` e ligar a edição da mesma.

    ![alt text](imagens/image-35.png)

00. Com uma ferramenta de selecção (e.g. **Selecionar por área**), seleccionar o troço fixo a cortar.

    ![alt text](imagens/image-37.png)

00. Na **Barra de Digitalização Avançada**, activar a ferramenta nativa do QGIS **Dividir elementos**. Neste caso não é necessário usar a ferramenta do CAOP Tools, porque esta camada não tem fontes nem troços parentes associados.

00. Desenhar uma linha que atravesse o troço fixo o mais próximo possível do extremo do novo troço. Clicar com o botão direito do rato para terminar.

    **Nota:** Não é necessário que o ponto de corte coincida ao milímetro com o extremo do novo troço, uma vez que o processo de geração do EuroBoundaries faz esse ajuste. Basta que o corte esteja no local expectável para o troço generalizado se ajustar.

    ![alt text](imagens/image-36.png)

00. Repetir para cada extremo de um novo troço que toque na costa ou na fronteira.

    **Nota:** No caso do novo troço atravessar ilhas, há que fazer mais que um corte nos troços fixos.

    ![alt text](imagens/image-41.png)

00. Na **Barra de Digitalização**, carregar em **Guardar as edições da camada**.



:::

### Unir duas (ou mais) áreas administrativas

Outro processo comum será a união de uma ou mais freguesias. Ou seja, a eliminação das duas fronteiras.

**NOTA: Durante este procedimento irá ser necessário usar novos códigos (dtmnfr) para as Entidades Administrativas (Uniões de Freguesias) resultantes. A criação e gestão destes códigos é da inteira responsabilidade do Instituto Nacional de Estatística (INE).**

#### Resumo

* Registar uma nova fonte que justifique a alteração
* Adicionar uma nova entidade administrativa que una as entidades anteriores
* Adicionar um centroide de identificação da nova área administrativa
* Eliminar os troços e centroides obsoletos
* Eliminar Entidade Administrativa obsoleta
* Atribuir a nova fonte a todos os troços que delimitam a nova area administrativa

#### Descrição passo a passo

Vamos então ver o processo passo a passo

:::columns

**Registar uma nova fonte que justifique a alteração**

01. Na toolbar `CAOP tools`, editar o campo **Motivo** com a descrição das alterações se vão fazer (e.g. `Criar União das Freguesias da Carvoeira e Ericeira`)

    ![alt text](imagens/image-83.png)

00. No Painel **Camadas**, seleccionar a camada `Fontes` e ligar a edição da mesma.

    ![alt text](imagens/image-25.png)

00. Na **Barra de Digitalização**, clique no botão **Adicionar registo** para adicionar uma nova fonte.

    ![alt text](imagens/image-26.png)

00. Preencha o formulário a informação relativa à nova fonte e clique em Ok.

    ![alt text](imagens/image-84.png)

**Adicionar uma nova entidade administrativa que una as entidades anteriores**

01. No Painel **Camadas**, seleccionar a camada `entidade_Administrativa` e ligar a edição da mesma.

    ![alt text](imagens/image-71.png)

00. Na **Barra de Digitalização**, clique no botão **Adicionar registo** para adicionar uma nova entidade administrativa.

    ![alt text](imagens/image-26.png)

00. Preencher o formulário com a informação relativa à nova entidade administrativa e clique em Ok.

    ![alt text](imagens/image-85.png)

 **Adicionar um centroide de identificação da nova área administrativa**

01. No Painel **Camadas**, seleccionar a camada `centroides_ea` e ligar a edição da mesma.

    ![alt text](imagens/image-74.png)

00. Na **Barra de Digitalização**, clique no botão **Adicionar elemento ponto** para adicionar um centroide em falta (e.g. o centroide da nova união de freguesias). Clicando depois no mapa para adicionar o ponto para a área administrativa em falta.

    ![alt text](imagens/image-75.png)

10. Preencher o formulário a informação relativa ao novo centroide com a entidade administrativa respectiva e clique em OK.

    ![alt text](imagens/image-86.png)

11. Se ainda não o tiver feito, gravar todas as camadas editadas até agora. Por uma questão de dependência das camadas, devemos começar por gravar a camada da entidade administrativa. No Painel **Camadas**, activar a camada `entidade_administrativa` e na **Barra de digitalizaçáo** clicar em **Guardar alterações à camada**.

    ![alt text](imagens/image-106.png)

12. Repetir o passo anterior para as camadas `fontes` e `centroides_ea.` 

**Eliminar os troços e centroides obsoletos**

12. Com a camada `centroides_ea` activa, usar uma qualquer ferramenta de selecçao (e.g. **Selecionar por area**), seleccionar os centroides obsoletos e clicar em **Eliminar selecionados**. Por fim, gravar as alterações à camada.

    ![alt text](imagens/image-89.png)

13. No Painel **Camadas**, seleccionar a camada `Troços` e ligar a edição da mesma.

    ![alt text](imagens/image-29.png)

14. Com a camada `troço` activa, usar uma qualquer ferramenta de selecçao (e.g. **Selecionar por area**), seleccionar o troço ou troços que compunham a fronteira entre as duas ou mais áreas administrativas a unir e clicar em **Eliminar selecionados**. Verificar com cuidado se todos os troços obsoletos são eliminados e por fim, gravar as alterações à camada.

    ![alt text](imagens/image-90.png)

**Eliminar Entidade Administrativa obsoleta**

00. Nesta fase geramos os master outputs tanto para perceber se tudo é gerado correctamente, mas principalmente para recalcular os campos ea_direita e ea_esquerda da camada dos troços e assim "libertar" as entidades administrativas obsoletas. Na barra de ferramentas **CAOP Ferramentas** clicar em **Actualizar outputs master**

    ![alt text](imagens/image-132.png)

00. Escolher a ligação à base de dados e a região a processar e carregar em **Executar**.

    ![alt text](imagens/image-131.png)

00. Convém inspeccionar o resultado. No painel das **Camadas** activar o grupo `master outputs` e verificar que o polígono que representa a união das freguesias na `camada áreas administrativas` foi criado correctamente.
    
    **NOTA:** Se o polígono não for gerado correctamente, poderá valer a pena correr as ferramentas de validação para ajudar a identificar e corrigir o problema.

00. Agora, já será possível eliminar as entidades administrativas obsoletas. No painel **Camadas**, clicar com o botão direito na camada `Entidades Administrativas` e escolher abrir tabela de atributos.

    ![alt text](imagens/image-127.png)

00. No canto inferior esquerdo da tabela de atributos selecionar **Mostrar todos os elemento** > **Filtro de Campos** > **Nome**

    ![alt text](imagens/image-81.png)

00. Usando o campo de filtro, podemos começar a escrever por um termo a procurar (e.g. `Aldeia do Bispo`) e seleccionamos a freguesias correcta e carregamos em Enter.

    ![alt text](imagens/image-133.png)

00. Isto irá filtrar aos elementos que contenham esse nome. Depois podemos selecionar a linha correspondente à freguesia, activar a edição e carregar em **Eliminar elementos seleccionados**.

    ![alt text](imagens/image-134.png)

00. Repetimos o passo anterior para todas as freguesias que foram unidas.

00. Na **barra de digitalização**, clicar no botão `Guardar alterações à camada`. Para enviar as alterações à camada entidades administrativas para a base de dados.

    ![alt text](imagens/image-106.png)

    Nota: Caso nesta fase surja um erro, é possível que nos tenhamos esquecido de eliminar e gravar algum centroide que ainda faz uso desta entidade administrativa.

**Adicionar fonte aos troços afectados**

De seguida, vamos adicionar a fonte que criamos nos primeiros passos a todos os troços que delimitam a nova união de freguesias. 

01. No painel **Camadas**, activar a camada `Troços`. Usando uma ferramenta de selecção (e.g. **Selecionar por área**) seleccionar todos os troços que delimitam a nova união de freguesias. É possível carregar na tecla **shift** para adicionar elementos a uma selecção já feita.

    ![alt text](imagens/image-139.png)

00. Na barra dos **Atributos**, escolher a opção **Abrir tabela de atributos (elementos selecionados)**

    ![alt text](imagens/image-140.png)

00. Na tabela de atributos da camada `troços`, activar a vista de formulário (1), seleccionar o separador das fontes (2) e escolher o primeiro troço da lista.

    ![alt text](imagens/image-142.png)


00. No separador `Fontes` podemos ver todas as fontes que contribuiram para o desenho ou existência deste troço. Clicar no botão **Activar modo de edição para a camada filha** e depois no **Adicionar elemento filho**.

    ![alt text](imagens/image-143.png)

00. No formulário que abre, comece a escrever no campo fonte_id as descrição do diploma (e.g. `667/2024`). Escolher na lista a fonte correcta. Carregar em **OK**.

    ![alt text](imagens/image-137.png)

00. formulário do troço, já deveremos ver listada a nova fonte, a verde. 
    
    ![alt text](imagens/image-144.png)

00. Repetir os passo anteriores selecionando um novo troço listados na tabela de atributos. De notar que, a ordem da listagem dos troços pode altera-se inesperadamente, no final do processo é conveniente vericar todos os troços, um a um, para confirmar que contém a nova fonte.

00. Por fim, no separador das fontes de qualquer um dos troços, gravar e desactivar a edição das fontes.

    ![alt text](imagens/image-145.png)

**Gerar outputs e validar**

Nesta fase, o processo está completo e podemos desactivar a edição de todas as camadas. Antes de darmos o processo por finalizado, devemos correr as ferramentas para gerar os novos polígonos e validar os resultados descritas em secções abaixo. 

:::

## Actualizar Outputs Master

Após quaisquer processos de edição, devemos actualizar os outputs dos schema master, para confirmarmos a qualidade das alterações. Isto pode ser feito por via do plugin QGIS ou via consola SQL.

### Usando o Plugin QGIS

01. Na barra **CAOP Tools**, clicar na ferramenta **Actualizar Outputs Master**..

    ![Alt text](imagens/image-14.png)

02. Escolher a ligação à base de dados desejada. Escolher a Região que se está a editar e carregar em **Executar**.

    ![Alt text](imagens/image-15.png)

Depois de executado, esta ferramenta actualiza as camadas de output CAOP, para os dados actuais, no schema `master`.

### Via Consola SQL
A mesma operação pode ser executada numa qualquer consola cliente postgreSQL (e.g. PSQL, PgAdmin, Dbeaver, QGIS DB Manager) ligada à base de dados, através da execução dos seguintes comandos escolhendo um dos prefixo da região (`cont`, `ram`, `raa_oci`, `raa_cen_ori`):

```sql
SELECT public.actualizar_poligonos_caop('master', 'cont');
SELECT public.actualizar_trocos('cont');
SELECT public.gerar_trocos_caop('master', 'cont', NULL::timestamp);
```

A título de exemplo, no QGIS, é possível executar comandos SQL da seguinte forma. No painel navegador, carregar o botão direito do rato na ligação à base de dados e escolher Executar SQL...

![alt text](imagens/image-146.png)

Escrever os vários comandos na consola, sempre separados por ponto-e-vírgulas, e clicar em Executar.

![alt text](imagens/image-147.png)

## Validar Outputs

Após actualizar os outputs do schema master, é essencial garantir a coerência geométrica e topológica das edições.

### Usando o Plugin QGIS

Para tal, no barra de ferramentas do plugin CAOP Tools, carregar no botão **Actualizar Validações**.

![Alt text](imagens/image-16.png)

1. Escolher a ligação à base de dados desejada
2. Escolher a Região que se está a editar
3. Carregar em Executar

![Alt text](imagens/image-17.png)

Esta ferramenta actualiza as camadas existentes no grupo **Validação**.

![Alt text](imagens/image-19.png "Alt text")

Cada camada representa um erro específico. O número no final indica o número de erros encontrados.

* `trocos_geometria_invalida` - Erros de geometria na camada trocos, comprimento 0, vertices duplicados.
* `trocos_dangle` -  Fins ou inicios de troços que não estão conectados a mais nenhum troço
* `trocos_cruzado` - Troços que cruzam outros troços sem que haja um corte ou que estão sorepostos em algum segmento
* `trocos_duplicado` -  Troços exactamente iguais e sobrepostos
* `centroides_duplicado` - centroides iguais no mesmo local
* `poligonos_temp_erro` - Polígonos sem centroide dentro ou com mais que um centroide (geralmente relacionado com algum dangle)
* `diferencas_geom_gerado_publicado` - Mostra a diferença em termos de geometrias (polígonos) entre a versão de output e uma camada de referência (neste caso, a CAOP Publicada)

**Nota:** As validações referentes aos troços, podem ser executadas sem ser necessário correr o Actualizar Outputs Master. Apenas é necessário que todas as edições da camada estejam gravados na base de dados.

### Via Consola PostgreSQL

A mesma operação pode ser executada numa qualquer consola cliente postgreSQL (e.g. PSQL, PgAdmin, Dbeaver, QGIS DB Manager) ligada à base de dados, através da execução dos seguintes comandos escolhendo um dos prefixo da região (`cont`, `ram`, `raa_oci`, `raa_cen_ori`):

```sql
SELECT public.actualizar_validacao('cont');
```

Tal como via GUI, este comando actualiza as vistas materializadas existentes no schema `validacao` para a região escolhida

## Gerar output CAOP (Admin)

Uma vez satisfeitos com todas as alterações para uma nova versão da CAOP, será necessário guardar os outputs finais num schema que não o master `master`.  Podemos fazê-lo através do plugin QGIS ou via consola SQL. Em ambos os casos, **a operação requer permissões de Administrador**.

### Via Plugin QGIS

01. Na barra de ferramentas **CAOP Tools**, clicar na ferramenta **Gerar CAOP**.
 
    ![Alt text](imagens/image-18.png)

02. Na janela **Gerar Versão CAOP**:
    * Indicar a ligação à base de dados
    * Escolher o nome adequado para o schema (e.g. caop2024)
    * Escolher a Região a gerar
    * Na data, indicar o dia e hora e hora actuais
    * Carregar em **Executar**

![Alt text](imagens/image-20.png)

NOTA: Esta ferramenta pode ser usada para gerar os estado da CAOP numa data anterior à actual, bastando para isso colocar uma data diferente.

Caso se pretenda, podemos executar esta ferramenta em modo de execução em lote para todas as regiões carregando no botão **Executar em Lote**.

![Alt text](imagens/image-21.png)

### Registar nova versão CAOP (Admin)

Executadas todas as alterações necessárias para aquele ano ou versão, é conveniente registar uma nova versão CAOP. Esse registo é feito através data tabela `versioning.versao`. **Esta operação requer permissões de Administrador**

01. NO projecto QGIS, no grupo versioning, carregar com o botão direito do rato na camada e escolher **Abrir tabela de atributos**.
02. Ligar a edição da camada e clicar no botão **Adicionar elemento**
03. Preencher o formulário, escolhendo um nome para a versão, e opcionalemnte uma descrição. Na data_hora devemos escolher uma pouco depois das últimas alterações. Clicar em **OK**

   ![Alt text](imagens/image-22.png)

04. Gravar a camada `Versões`

Assim, no futuro, para gerar o output para esta versão, podemos usar o nome da versão na ferramenta **Gerar CAOP** em vez de uma data.

   ![Alt text](imagens/image-23.png)

### Gerar tabelas de estatisticas

### Gerar vistas de estatísticas (Admin)

Tendo uma versão CAOP gerada num schema para todas as regiões, podemos criar as vistas com as estatísticas de áreas e número de unidades administrativas: `areas_freguesias`, `areas_municipios`, `areas_distritos`, `areas_pais` e `numero_divisoes_pais`.

Para esse efeito foi criada uma função PgPlSQL na base de dados, que pode ser executada a partir de qualquer software cliente do PostgreSQL. **Esta operação requer permissões de Administrador**

```sql
SELECT gerar_vistas_estatisticas(<nome do schema>);
```

Nota: Para execução desta função é necessário que dentro do schema escolhido já existam os outputs CAOP das quatro regiões (`cont`, `ram`, `raa_oci` e `raa_cen_ori`).

Por exemplo, para gerar as vistas de estatísticas no schema `caop2024`:

```sql
SELECT gerar_vistas_estatisticas('caop2024');
```

### Gerar outputs em formato Inspire (Admin)

Tendo uma versão CAOP finalizada, podemos criar outputs de acordo as normas inspire para que possam ser usados em serviços OGC.

Para esse efeito foi criada uma função PgPlSQL na base de dados para tornar este processo mais simples, recorrendo a qualquer software cliente do PostgreSQL. **Esta operação requer permissões de Administrador**

```sql
SELECT gerar_outputs_inspire(<nome do schema>,<regiao>,<data_hora>);
```

Nota: Para execução desta função é necessário que dentro do schema escolhido já existam os outputs CAOP respectivos.

Por exemplo, para testar os outputs Inspire no schema master para todas as regiões podemos correr o comando:

```sql
SELECT gerar_outputs_inspire('master','ram',now()::timestamp);
SELECT gerar_outputs_inspire('master','ram',now()::timestamp);
SELECT gerar_outputs_inspire('master','raa_oci',now()::timestamp);
SELECT gerar_outputs_inspire('master','raa_cen_ori',now()::timestamp);
```

Para gerar os outputs inspire para uma versão CAOP finalizada (e.g. `v2024`)

```sql
SELECT gerar_outputs_inspire('caop2024','cont','v2024');
SELECT gerar_outputs_inspire('caop2024','ram','v2024');
SELECT gerar_outputs_inspire('caop2024','raa_oci','v2024');
SELECT gerar_outputs_inspire('caop2024','raa_cen_ori','v2024');
```

### Gerar outputs em formato Euroboundaries (Admin)

Tendo uma versão CAOP finalizada, podemos criar outputs no formato EuroBoundaries. 

Para esse efeito foi criada uma função PgPlSQL na base de dados para tornar este processo mais simples, recorrendo a qualquer software cliente do PostgreSQL. **Esta operação requer permissões de Administrador**

```sql
SELECT gerar_outputs_euroboundaries(<nome do schema>,<data_hora>);
```

Nota: Para execução desta função é necessário que dentro do schema escolhido já existam os outputs CAOP respectivos.

Por exemplo, para testar os outputs Euroboundaries no schema master podemos correr o comando:

```sql
SELECT gerar_outputs_euroboundaries('master',now()::timestamp);
```

Para gerar os outputs EuroBoundaries para uma versão CAOP finalizada (e.g. `v2024`)

```sql
SELECT gerar_outputs_euroboundaries('caop2024','v2024');
```

No schema escolhido encontrão as tabelas `ebm_a`, `ebm_nam` e `ebm_nuts`.

## Layouts de impressão (Admin)

Tendo uma versão CAOP finalizada, é possível imprimir alguns mapas usando o projecto QGIS `atlas_de_impressao`, guardado na base de dados, no schema `public`. Este projecto contém vários layouts de impressão:

* **República Portuguesa (A3)** - mapa único do país com a divisão por distritos e ilhas

    ![República Portuguesa (A3)](imagens/layout_republica_portuguesa.png)

* **Atlas Municípios (A3) com localizacao** - uma página por município  com a divisão em Freguesias, o enquadramento em termos de distrito ou ilhas e no país (e.g. Torre de Moncorvo)

    ![Atlas Municípios (A3)](imagens/layout_atlas_municipios.png)

* **Atlas Distritos (A3)** - uma página por distrito com a divisão em municípios e o enquandramento nas NUTS (e.g. Braga)

    ![Atlas Distritos (A3)](imagens/layout_atlas_distritos.png)

* **Atlas NUTS (A3)** - uma página por nível NUTS (NUTS 1, 2 e 3) (e.g. NUTS 3)

    ![Atlas NUTS (A3)](imagens/layout_atlas_nuts.png)

Os layouts usam as vistas materializadas do schema `layouts`, que **têm de ser refeitas a cada nova versão da CAOP**. Para isso foi criada uma função PgPlSQL na base de dados. **Esta operação requer permissões de Administrador**

```sql
SELECT public.gerar_vistas_wgs84_layouts(<nome do schema>);
```

Por exemplo, usando o schema da versão CAOP 2025 (e.g. `CAOP2025`):

```sql
SELECT public.gerar_vistas_wgs84_layouts('CAOP2025');
```

Este comando pode ser executado em qualquer consola cliente PostgreSQL (e.g. PSQL, PgAdmin, Dbeaver, QGIS DB Manager) ligada à base de dados. No QGIS, no Painel Navegador, carregar com o botão direito do rato na ligação à base de dados de produção e escolher Executar SQL...

![alt text](imagens/image-146.png)

Escrever o comando na consola e clicar em Executar.

![alt text](imagens/layout_executar_sql.png)

Depois de executado o comando e refeitas as vistas:

1. No QGIS, no painel **Navegador**, expandir a ligação PostgreSQL à base de dados `caop`, o schema `public` e abrir o projecto `atlas_de_impressao` (duplo clique).

   ![alt text](imagens/image-149.png)

2. No menu **Projecto > Composições**, abrir o layout pretendido.

   ![alt text](imagens/image-150.png)

3. Na barra de ferramentas **Atlas**, activar a pré-visualização do atlas (**Pré-visualizar Atlas**) e confirmar que as páginas estão correctas. 

   ![alt text](imagens/image-151.png)

   **Nota:** O layout **República Portuguesa (A3)** não usa atlas e pode ser exportado directamente.

4. Ainda na barra de ferramentas **Atlas**, exportar as páginas do atlas no formato desejado, usando os botões **Exportar Atlas como Imagens**, **Exportar Atlas como SVG** ou **Exportar Atlas como PDF**.

   ![alt text](imagens/image-152.png)

5. Após indicar a directoria onde guardar os ficheiros exportados, definir as opções de exportação (variam consoante o formato) e clicar em **gravar**.

   ![alt text](imagens/image-153.png)

   O processo de exportação pode demorar algum tempo. O nome de cada ficheiro é gerado automaticamente, por exemplo:
    * Municípios: `A3_<dtmn>_<municipio>`
    * Distritos: `A3_distrito_<dt>_<distrito>`
    * NUTS: `A3_NUTS 1`, `A3_NUTS 2` e `A3_NUTS 3`

   ![alt text](imagens/image-154.png)

## Análise de histórico dos troços

Com frequência são pedidos esclarecimentos sobre a origem de um determinado limite da CAOP: desde quando existe, em que versões foi alterado e com base em que fontes. Para responder a estes pedidos foi criado o projecto QGIS `relatorios_de_trocos`, que reúne todas as versões da CAOP, desde a primeira até à actual, e várias formas de as visualizar.

O processo de análise divide-se em três partes:

1. Identificar as versões em que o limite foi alterado (tema **Time Controller - Categorias**);
2. Imprimir layouts comparativos das versões em que existiram alterações;
3. Obter as fontes associadas aos troços.

### Organização do projecto

No painel **Camadas**, as camadas estão organizadas nos seguintes grupos:

* **Actual 2022 +** - troços e centroides das versões a partir de 2022, geridas no actual modelo de dados;
* **Arquivo (2001 - 2021)** - troços e centroides das versões de 2008.1 a 2021 e polígonos das versões de 2001 a 2008 (para estas versões mais antigas apenas existem polígonos, representados só pelo contorno);
* **basemaps** - imagens de fundo (Google Satélite, OpenStreetMap, ortoSat2023);
* **Fonte e relacoes** - tabelas auxiliares com as fontes, versões e as relações entre troços e fontes.

  ![alt text](imagens/image-39.png)

O projecto tem dois temas de mapa principais, que mostram os dados de formas distintas:

* **Time Controller - Categorias** - mostra apenas a versão correspondente a um determinado momento, permitindo "percorrer" as versões ao longo do tempo;
* **Categorias** - permite ligar e desligar livremente as várias versões da CAOP, para as sobrepor e comparar.

Existe ainda um terceiro tema, **Atlas versao anterior**, que é usado automaticamente pelo layout de comparação entre versões consecutivas e não precisa de ser activado manualmente.

Em todos os temas e layouts, cada versão da CAOP tem sempre a mesma cor, tanto nos troços como nos centroides e polígonos, e as etiquetas são desenhadas com a cor da respectiva versão. Desta forma, é fácil reconhecer uma versão ao passar de um tema para outro ou ao comparar o mapa com os layouts impressos.

Para alternar entre temas, no topo do painel **Camadas**, clicar no botão **Gerir temas do mapa** (ícone do olho) e escolher o tema pretendido.

### Identificar alterações entre versões (Time Controller)

01. Usando as ferramentas de navegação, ampliar o mapa à área de interesse (e.g. o limite sobre o qual foi pedido o esclarecimento).

00. No botão **Gerir temas do mapa** do painel **Camadas**, activar o tema **Time Controller - Categorias**.

    ![alt text](imagens/image-45.png)

00. Abrir o painel do controlador temporal no menu **Ver > Painéis > Controlador Temporal** (ou carregando no botão com o ícone do relógio na barra **Navegação do mapa**).

    ![alt text](imagens/image-47.png)

00. No painel **Controlador Temporal**, clicar no botão **Ligar navegação animada temporal** (ícone do relógio com a seta) para activar a navegação no tempo. Depois clicar em **Set Full Range**, para garantir que todo intervalo de tempo é considerado.

    ![alt text](imagens/image-59.png)

00. Arrastar a barra do tempo, lentamente, da esquerda para a direita, observando os troços na área de interesse. A versão CAOP que está a ser mostrada em cada momento aparece no texto no canto inferior direito do mapa. Tomar nota das versões em que o limite muda de posição (ou aparece/desaparece).

    ![alt text](imagens/image-60.png)

### Imprimir comparações entre versões consecutivas (atlas)

Identificadas as versões em que existiram alterações, podemos imprimir ou exportar mapas comparativos usando o layout **Comparação entre versões consecutivas (atlas)**. Este layout é um atlas com uma página por cada par de versões consecutivas (versão anterior VS versão seguinte), indicando no texto as versões comparadas e a respectiva data de publicação.

O mapa do layout segue o tema **Atlas versao anterior**, pelo que em cada página são mostradas apenas as duas versões comparadas, independentemente do tema activo no mapa do QGIS. A versão anterior é desenhada com uma linha mais grossa e a versão seguinte com uma linha fina por cima, nas cores da respectiva versão. Assim, onde as duas versões coincidem vê-se a linha fina sobre a grossa, e onde o limite foi alterado as duas linhas aparecem separadas.

01. No menu **Projecto > Composições**, abrir o layout **Comparação entre versões consecutivas (atlas)**.

    ![alt text](imagens/image-61.png)

00. Na barra de ferramentas **Atlas**, activar a pré-visualização do atlas (**Pré-visualizar Atlas**).

    ![alt text](imagens/image-62.png)


00. No **Painel Itens**,  seleccionar o elemento do mapa (map).

![alt text](imagens/image-64.png)

00. No painel **Propriedades do item**, clicar no botão **Definir a extensão do mapa para corresponder à extensão do enquadramento principal**, para que o mapa mostre a área de interesse do mapa do QGIS.

    ![alt text](imagens/image-65.png)

00. Se necessário, ajustar a posição do mapa com a ferramenta **Mover conteúdo do item**, clicar e arrastar para mover o interior. Ctrl + roda do rato para proximar e afastar.

    ![alt text](imagens/image-66.png)

00. No painel **Propriedades do item**, também pode ajustar directamente o valor da **Escala**.

    ![alt text](imagens/image-67.png)


00. Para exportar todas as comparações, na barra de ferramentas **Atlas**, usar os botões **Exportar Atlas como Imagens** ou **Exportar Atlas como PDF**.

    ![alt text](imagens/image-68.png)

00. Em alternativa, para exportar apenas as comparações onde existiram alterações (anotadas na secção anterior), navegar até à página respectiva com as setas da barra **Atlas** (ou escolhendo-a na lista de páginas) e usar os botões de exportação normais do layout (**Exportar como imagem** ou **Exportar como PDF**), que exportam apenas a página actual. 

    ![alt text](imagens/image-69.png)


    Exemplo de uma comparação entre duas versões consecutivas com alterações:

    ![alt text](imagens/image-73.png)

### Comparação livre de versões

Em alternativa ao Time Controller, o tema **Categorias** permite ligar e desligar livremente as várias versões da CAOP no painel **Camadas**, para sobrepor quaisquer duas ou mais versões (não necessariamente consecutivas).

Para imprimir o que estiver a ser mostrado no mapa do QGIS, usar o layout **Comparação livre de versões**. Tal como no layout anterior, seleccionar o elemento do mapa, usar o botão **Definir a extensão do mapa para corresponder à extensão do enquadramento principal**, ajustar a escala se necessário e exportar com **Exportar como imagem** ou **Exportar como PDF**.

### Verificação das fontes

Em ambas as camadas de troços `trocos_all_actual_wgs84` e `trocos_all_arquivo_wgs84` é possivel consultar para cada troço o conjunto de fontes que a justificam. Existem várias formas de o fazer. A mais directa será usar a ferramenta identificar elementos.

00. Activar o tema **Categorias**.

![alt text](imagens/image-76.png)

00. Seleccionar uma das camadas de troços e ligar as versões que façam sentido.

    ![alt text](imagens/image-77.png)

00. Seleccionar a ferramenta Identificar Elementos e clicar por cima do troço desejado.

    ![alt text](imagens/image-78.png)

00. Nesta fase aparecerá o formulário de atributos do elemento, onde na base poderá consultar as fontes associadas ao troço.

    ![alt text](imagens/image-79.png)


Para facilitar a listagem das fontes de vários troços de uma vez, o projecto inclui duas ferramentas de processamento (modelos do projecto):

* **Lista fontes dos troços seleccionados (2022+)** - para troços das versões actuais;
* **Lista fontes dos troços seleccionados (2008.1 - 2021)** - para troços das versões de arquivo.

01. No painel **Camadas**, seleccionar a camada de troços de interesse (e.g. `trocos_all_actual_wgs84` ou `trocos_all_arquivo_wgs84`) e, com uma ferramenta de selecção (e.g. **Selecionar por área**), seleccionar os troços de interesse.

    ![alt text](imagens/image-80.png)

00. Abrir a **Caixa de ferramentas de processamento** (menu **Processamento > Caixa de ferramentas**) e, em **Modelos do projecto**, fazer duplo clique na ferramenta respectiva (2022+ ou 2008.1 - 2021).

    ![alt text](imagens/image-82.png)

00. No diálogo da ferramenta, indicar a **Ligação à Base de Dados**. Clicar em **Executar**.

    ![alt text](imagens/image-88.png)

00. No final do processo, é adicionada ao projecto uma nova camada `SQL Layer` com a listagem de todas as fontes por troço. Pode abrir a tabela de atributos, para ver os resultados.

    ![alt text](imagens/image-112.png)

00. Depois pode seleccionar as linhas de interesse e copiar para, por exemplo colar numa folha de cálculo e formatar antes de colocar num email ou relatório.

    ![alt text](imagens/image-103.png)

    ![alt text](imagens/image-113.png)


