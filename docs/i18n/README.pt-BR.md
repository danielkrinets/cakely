<div align="center">

<img src="../assets/icon-256.png" width="128" height="128" alt="Ícone do Cakely">

# Cakely

**Veja o que está ocupando o disco do seu Mac — e recupere o espaço.**

Um analisador de espaço em disco rápido e nativo para macOS: uma lista de pastas ordenada, um mapa de blocos e um gráfico de pizza, tudo em uma janela tranquila.

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple&logoColor=white)](#requisitos)
[![Apple Silicon + Intel](https://img.shields.io/badge/universal-Apple_Silicon_%7C_Intel-8AB4F8)](#requisitos)
[![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)](#compilar-a-partir-do-código-fonte)
[![11 languages](https://img.shields.io/badge/languages-11-6FD3C4)](#idiomas)
[![Free](https://img.shields.io/badge/price-free-6FD3C4)](#)

[English](../../README.md) ·
[Русский](README.ru.md) ·
[Español](README.es.md) ·
[Français](README.fr.md) ·
[Deutsch](README.de.md) ·
**Português** ·
[简体中文](README.zh-Hans.md) ·
[日本語](README.ja.md) ·
[हिन्दी](README.hi.md) ·
[العربية](README.ar.md) ·
[עברית](README.he.md)

<img src="../screenshots/blocks.png" width="860" alt="Cakely mostrando uma lista de pastas e um mapa de blocos">

</div>

## Por que o Cakely

Seu disco está cheio e o macOS diz “Dados do Sistema: 200 GB”. O Cakely analisa um disco ou qualquer pasta em segundos e mostra exatamente para onde foi o espaço — até o arquivo — sem abas, assistentes ou ofertas pagas.

- **Uma janela, três visualizações.** Em cima, as pastas ordenadas por tamanho; embaixo, um **mapa de blocos** ou um **gráfico de pizza**. Arraste o divisor para dar mais espaço a um ou ao outro.
- **Um clique para ir mais fundo.** Clique em uma pasta da lista, em um bloco ou em uma fatia para abri-la. Cada linha de pasta já mostra seus maiores itens, então você quase nunca abre nada às cegas.
- **Sem ruído.** Centenas de arquivos minúsculos são agrupados em um único bloco “mais N” em vez de uma nuvem de pontinhos ilegíveis. Cadeias de pastas únicas como `rust › target › release › deps` são puladas automaticamente.
- **Limpeza segura.** Passe o ponteiro sobre uma linha → *Mover para o Lixo*. Tudo vai para o Lixo, então você ainda pode mudar de ideia.
- **Abre na hora da próxima vez.** A última análise de cada disco e pasta fica salva no seu Mac, então depois de reiniciar você vê o resultado imediatamente e só analisa de novo quando quiser.
- **Números honestos.** Links físicos são contados uma vez, arquivos esparsos pelo uso real, arquivos do iCloud não baixados são marcados, pastas que o macOS não nos deixa ler aparecem com uma dica de como dar acesso, e o espaço que ninguém vê (sistema, instantâneos) é mostrado à parte.
- **Rápido.** Um analisador multithread baseado em `getattrlistbulk(2)` — uma pasta pessoal com milhões de arquivos em cerca de meio minuto.
- **Do seu jeito.** Tema claro, escuro ou igual ao sistema, seis cores de destaque, 11 idiomas. Sem conta, sem rede, sem telemetria.

<div align="center">
<img src="../screenshots/pie.png" width="49%" alt="Visualização em gráfico de pizza">
<img src="../screenshots/light.png" width="49%" alt="Tema claro">
</div>

## Download

O Cakely é **gratuito**: sem anúncios, sem assinaturas e sem compras no app.

Baixe o `Cakely.dmg` na página de [Releases](../../../../releases) — uma única versão universal para Apple Silicon e Intel. Se o Cakely ajudou você a liberar espaço, você pode apoiar o desenvolvimento com uma doação.

## Requisitos

- macOS 14 Sonoma ou posterior
- Mac com Apple Silicon ou Intel (binário universal)

## Idiomas

English, Русский, Español, Français, Deutsch, Português (Brasil), 简体中文, 日本語, हिन्दी, العربية, עברית.
O Cakely segue o idioma do seu macOS; você também pode escolher um em **Ajustes → Idioma**. Árabe e hebraico usam layout da direita para a esquerda.

Encontrou uma tradução esquisita? Edite [`Prototype/Sources/Localizable.xcstrings`](../../Prototype/Sources/Localizable.xcstrings) e abra um pull request.

## Compilar a partir do código-fonte

```bash
brew install xcodegen
git clone https://github.com/danielkrinets/cakely.git
cd cakely/Prototype
xcodegen generate
open CakelyPrototype.xcodeproj   # or:
xcodebuild -project CakelyPrototype.xcodeproj -scheme Cakely -configuration Debug build
```

Gere o instalador universal (`Installer/Cakely.dmg`):

```bash
pip3 install dmgbuild
./Installer/build_dmg.sh
```

## Como funciona

| Parte | Arquivo |
|---|---|
| Analisador — pool de threads sobre `getattrlistbulk(2)`, links físicos sem duplicação, tamanhos alocados, sem seguir links simbólicos | [`Scanner.swift`](../../Prototype/Sources/Scanner.swift) |
| Modelo de árvore e formatação | [`Models.swift`](../../Prototype/Sources/Models.swift) |
| Análises salvas — formato binário compacto, compactado com LZFSE | [`ScanStore.swift`](../../Prototype/Sources/ScanStore.swift) |
| Mapa de blocos — treemap “squarified”, agrupamento “mais N” | [`TreemapView.swift`](../../Prototype/Sources/TreemapView.swift) |
| Gráfico de pizza — anéis concêntricos (sunburst) | [`SunburstView.swift`](../../Prototype/Sources/SunburstView.swift) |
| Lista de pastas, barra de caminho, linha de status | [`ExplorerView.swift`](../../Prototype/Sources/ExplorerView.swift) |
| Estado do app, análise, Lixo, marcadores do sandbox | [`AppModel.swift`](../../Prototype/Sources/AppModel.swift) |

O Cakely roda no App Sandbox. Ele só lê o que você escolhe no seletor de pastas padrão do macOS e lembra essa permissão com um marcador de escopo de segurança (security-scoped bookmark). Para analisar todo o disco de inicialização, conceda **Acesso Total ao Disco** em Ajustes do Sistema → Privacidade e Segurança.

As notas completas de pesquisa e arquitetura estão em [`docs/phase-1-research-architecture.md`](../phase-1-research-architecture.md).

## Privacidade

Tudo fica no seu Mac. O Cakely não faz nenhuma solicitação de rede, não tem análises de uso e não precisa de conta. As análises salvas ficam no contêiner do próprio app e podem ser apagadas em **Ajustes → Dados**.

## Contribuir

Relatos de bugs e pull requests são bem-vindos — principalmente traduções e melhorias de acessibilidade. Por favor, mantenha a interface simples: menos botões, palavras claras.

## Licença

O código do Cakely é **aberto para leitura, mas não é open source**. Você pode ler o código e enviar contribuições, mas não pode copiá-lo, modificá-lo, redistribuí-lo nem publicar versões próprias. Todos os direitos reservados — veja [LICENSE](../../LICENSE).
