# bot-pokeidleworld-nim ⚡

Automação autônoma nativa para **Poke Idle World Online** reescrita 100% em **Nim 2.2** com modelo de gerenciamento de memória ORC (`--mm:orc`), zero overhead de Garbage Collector e ultra-baixo consumo de memória RAM.

## 🚀 Destaques da Arquitetura Nim
- **100% Paridade de Heurística e Métricas**: Compatível com as métricas JSON de telemetria expostas na porta padrão (`3007`) sob `/api/status`.
- **Motor Anti-Detecção com Pacing e Jitter Orgânico**: Variação randômica de $\pm 20\%$ nos intervalos de caça e ações para evitar assinaturas temporais determinísticas.
- **Operação 24/7 Contínua sem Pausas Forçadas**: Otimizado para jogabilidade de idle contínua.
- **Protocolo Nativo Sharded WebSocket**: Sharding dinâmico baseado em DJB2 hash de JWT claims, renovação automática de access token via `/api/auth/refresh`, claim de diárias e watchdog de caça.
- **Consumo de Memória Extremamente Reduzido**: Binário estático e compacto compilado via Zig toolchain.

## 📦 Compilação
```bash
nim c --os:linux --cpu:amd64 --gcc.exe:zigcc-linux-gnu.bat --gcc.linkerexe:zigcc-linux-gnu.bat -d:ssl -d:release -o:bot-pokeidleworld-linux-nim main.nim
```

## ⚙️ Configuração
Copie `accounts.example.json` para `accounts.json` e insira suas credenciais:
```json
[
  {
    "id": "acc-1",
    "name": "Treinador Principal",
    "enabled": true,
    "credentials": {
      "token": "seu-token-jwt",
      "refreshToken": "seu-refresh-token",
      "email": "user@exemplo.com",
      "password": "senha-segura"
    },
    "settings": {
      "huntTarget": "auto",
      "autoWeakness": true,
      "autoHunt": true,
      "autoCatch": true,
      "autoDaily": true,
      "autoSell": true
    }
  }
]
```

## Mini IA especialista neste programa

Este programa tem uma mini IA dentro dele (`mini_ia.nim`), especialista somente nele: nao conversa, nao sabe do mundo e nao muda nenhuma regra do programa. Ela le medidas internas e ajusta o backoff inicial de reconexao do WebSocket (teto de 60000 ms e dobra a cada queda seguem como estavam), dentro do limite 2000..20000 ms (padrao 4000 sem dados, comportamento atual preservado). Pesos ternarios -1/0/+1 (1,58 bit, empacotados 5 por byte), inferencia por soma/subtracao e aprendizado com o resultado do ajuste (`registrarResultado`). Teste: `nim c --mm:orc -d:release -r testar_mini_ia.nim`.

Log persistente da mini IA: cada aprendizado (`registrarResultado`) anexa uma linha legivel em `mini_ia.log` no diretorio de trabalho, no formato `ts=<epoch> entradas=<csv normalizado> ajuste=<saida> resultado=bom|ruim pesos=<hex ternario> sombra=<csv>`, sem segredo nem dado de conta. Ao iniciar, ela rele a ultima linha valida e retoma pesos e sombra, entao nao perde o que coletou ao reiniciar; apagar `mini_ia.log` zera o aprendizado. O caminho e parametrizavel em `novaMiniIaPokeIdleWorld(caminho)` e `""` desliga o log.
