# MM17 | Estudo de arquitetura e implantação (princípios de Stardew Valley → Ilha Viva)

Escopo: o que torna a arquitetura de Stardew legível e habitável, convertido em **regras próprias** da Ilha Viva (Madagascar ficcional). Princípios, não cópia de mapa, planta, sprite ou paleta. Fontes consultadas: wiki/mapa oficial citados em `MM17_AUDITORIA_EXTERIORES.md`, `qa_local_stardew/` (referência local, não versionada, não usada como imagem de geração) e as branches `mm17-interiores-compartimentados` / `mm17-exteriores-implantacao` (integradas). Acabamento: `interior_casa_d` (padrão definitivo do Yan). Estado: **estudo + critérios; nada aprovado**.

## 1. Distribuição e bairros
- Povoado = **um centro público** (praça/loja/clínica/prefeitura) com **bairros residenciais em arco** ligados por vias principais; construções de serviço (carpintaria, mineração, pesca) ficam **na borda do uso**, junto ao seu recurso (montanha, rio, costa).
- Regra Ilha Viva: praça como espaço intencional (poço, banco, remessa) ≠ retângulo de ladrilho; mercearia na frente pública; Teo na costa (pesca/secagem); oficina no eixo de entrega; beneficiamento junto à fazenda. Novos lotes por **regiões e migração de save**, nunca comprimindo o povoado.

## 2. Geografia, relevo e estradas
- Caminho **segue o terreno e leva a uma porta, pasto ou pátio**; via principal larga, secundária estreita, trilha de terra no uso diário; rio/lagoa dividem bairros e exigem ponte/vau.
- Regra: borda orgânica (sem recortes retos de chão), solo por finalidade (check_materiais_terreno), vegetação em camadas; caminho final ≠ faixa de 1 tile. Gate `check_acessos_edificios` (444 cenários) mantém porta→via sempre conectada.

## 3. Fachada, telhado, parede, porta, janela (leitura do volume)
- Vista **frontal 3/4 ortogonal**: plano superior do telhado visível (2 águas), parede vertical legível (≈ 2 células de altura + beiral), porta com batente e soleira, janela com caixilho e peitoril; **base com sombra de contato**. Nunca "elevação frontal plana" (causa do vão preto da oficina).
- Silhueta por função (loja = vitrine+letreiro; pescador = alpendre de redes; oficina = pilares+recepção+depósito; celeiro = porta de manejo+humana; estufa = cobertura translúcida) **mantendo o mesmo acabamento** (contorno seletivo, textura de madeira/reboco, paleta quente da casa_d).
- Proporção: porta ≈ jogador (28 px) + folga; casa 78–100 px de altura (régua). Âncora da porta medida, não estimada.

## 4. Quintais, jardins, cercas, áreas de trabalho
- Cada lote tem **frente (pública), lateral (serviço) e fundo (trabalho)**: horta/caixa/lenha/varal/poço no uso diário; cerca só onde separa manejo (galinheiro, pasto), não padrão em todos os lotes; portão na linha da rota.
- Fazenda: casa no canto, **construções úteis em eixo de circulação** (galinheiro→celeiro→silo), espaço de manobra e **reserva de expansão** declarada na implantação.

## 5. Interiores: plantas distintas e funcionais
- Cada edifício tem **programa próprio** (público/privado/trabalho/estoque) e circulação própria; cômodos separados por parede física e porta (contratos `contratos_arquitetura.json`, gates de comodos/circulação). Casa: sala-cozinha + quarto; loja: salão + serviço + estoque; oficina: recepção + bancada + depósito.
- **Circulação** de jogador, residentes e animais é testada (alcançabilidade, atendente atrás do balcão, portinhola animal ≠ porta humana).
- Acabamento: parede com altura e viga, piso de tábua com junta, móveis com contorno e sombra (família casa_d). Hoje as salas `*_f1` em produção estão **em outra linguagem** → corrigir por família.

## 6. Integração natural/construído e reformas progressivas
- Construções assentam no terreno (grama/terra batida na base, sombra, vegetação encostando), nunca "carimbadas".
- **Reforma = volume e anexos, não só cor**: casa_inicial (1 sala + quarto) → casa_reforma (sala, cozinha, quarto, despensa) → ampliações; ruína → cabana → Casa de Beneficiamento. Cada estado mantém porta/frente durante a obra, com canteiro lateral (já corrigido: `canteiro_cabana_a` em (49,8)).

## Critérios de aceite (para qualquer fachada/sala antes de multiplicar)
1. Mesmo acabamento da casa_d lado a lado, mesma escala, com o jogador (IV-21: inferior ⇒ corrigir; comparável/superior ⇒ evidência).
2. Altura/volume: parede legível, telhado com plano superior, base com contato.
3. Planta própria + circulação testada; porta ancorada e caminhável do exterior ao interior.
4. Implantação: lote (frente/lateral/fundo), caminho até a porta, expansão reservada.
5. Captura em cena real (antes/depois) — **a ser feita; hoje só há composição por pipeline**.

## Próximos passos executáveis
- Fachada piloto (casa): ver `Obsidian/evidencias/mm17/padrao_casa_d/COMPARATIVO.md` (seção Fachada). Método a testar: **pixen** (o que produziu a casa_d) com prompt "top-down frontal 3/4, contorno seletivo escuro, madeira texturizada"; custo observado 1,0/chamada; exige exceção registrada na trava `tools/bloqueio_interiores.json` e autorização específica.
- Altura de parede no motor modular (3 células de parede opcionais por planta) para igualar a casa_d.
