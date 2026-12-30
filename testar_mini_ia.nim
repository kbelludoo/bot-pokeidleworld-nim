## Teste da mini IA do bot-pokeidleworld-nim: empacotamento ternario,
## limite do ajuste e aprendizado mudando a saida.
import std/[unittest, os, strutils]
import mini_ia

suite "mini IA bot-pokeidleworld-nim":
  test "empacotamento ternario 5 por byte sem erro":
    var pesos: seq[int]
    for i in 0 ..< 20: pesos.add((i mod 3) - 1)
    let bytes = empacotarTernario(pesos)
    check bytes.len == 4
    check desempacotarTernario(bytes, 20) == pesos

  test "sem dados devolve a base e extremo respeita o limite":
    let ia = novaMiniIaPokeIdleWorld("")
    check ia.backoffInicialMs(MedidasPokeIdleWorld()) == AjusteBase
    var m = MedidasPokeIdleWorld()
    m.falhasSeguidas = 1000.0
    let ajuste = ia.backoffInicialMs(m)
    check ajuste >= AjusteMinimo and ajuste <= AjusteMaximo

  test "aprendizado muda a saida":
    var ia = novaMiniIaPokeIdleWorld("")
    var m = MedidasPokeIdleWorld()
    m.falhasSeguidas = 5.0
    let antes = ia.backoffInicialMs(m)
    for _ in 1 .. 30:
      ia.registrarResultado(m, funcionou = false)
    let depois = ia.backoffInicialMs(m)
    echo "  ajuste antes=", antes, " depois de aprender=", depois,
         " pesos=", ia.pesos, " empacotados=", ia.pesosEmpacotados().len, " byte(s)"
    check depois != antes
  test "log persistente: aprende, grava legivel e retoma ao reiniciar":
    let caminho = getTempDir() / "mini_ia_bot-pokeidleworld-nim_teste.log"
    if fileExists(caminho): removeFile(caminho)
    var ia = novaMiniIaPokeIdleWorld(caminho)
    var m = MedidasPokeIdleWorld()
    m.falhasSeguidas = 5.0
    for _ in 1 .. 30:
      ia.registrarResultado(m, funcionou = false)
    check fileExists(caminho)
    let conteudo = readFile(caminho)
    check "entradas=" in conteudo
    check "resultado=ruim" in conteudo
    check "pesos=" in conteudo
    echo "  ultima linha do log: ", conteudo.splitLines()[^2]
    var retomada = novaMiniIaPokeIdleWorld(caminho)
    check retomada.pesos == ia.pesos
    check retomada.backoffInicialMs(m) == ia.backoffInicialMs(m)
    removeFile(caminho)
    check novaMiniIaPokeIdleWorld(caminho).pesos == novaMiniIaPokeIdleWorld("").pesos
    writeFile(caminho, "linha corrompida sem pesos\\n")
    check novaMiniIaPokeIdleWorld(caminho).pesos == novaMiniIaPokeIdleWorld("").pesos
    removeFile(caminho)
