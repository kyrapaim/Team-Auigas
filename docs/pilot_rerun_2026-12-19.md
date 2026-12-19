# Pilot rerun after the math fixes · 19 December 2026

For Kyra to score with the rubric in `docs/pilot_quality_review.md` (PR #6). The lessons below are **AI-generated** and copied unchanged from the server's output. Howard checked the arithmetic. The scores below are an AI-assisted review for Kyra. Independent human and teacher scoring remains pending.

## What changed since the pilot

- **A. Stricter prompt and checked worked examples.** The prompt now carries the review's rules (one percentage convention, a cell showing 10% is never divided by 100 again, successive changes shown step by step with the net rate checked on the starting value, exact fractions, no ENEM frequency claims). Every calculation in the steps comes back with its own expression, and the server recomputes it.
- **B. Second AI review.** Another Claude Opus 5.5 call reads the plan and lists wrong math written in words. If either check finds a problem, the plan is rewritten once with the problems listed and checked again. A plan that still fails is not shown or cached.
- Kyra's three failures are now server tests (`server/tests/test_lesson_plan.py`).

## Setup

- Same requests as T06, T09 and T10 in `docs/lesson_plan_test_cases.md`.
- Called `make_plan` directly with the repo's four-skill `server/data/curriculum.json`, like the pilot. No plan cache, no Supabase writes.
- Model `claude-opus-5-5`, effort `medium`, fallbacks on. One run per case; no retries.

## Summary

| Case | Grade and audience | Codes cited | Claude calls | Fix rounds | Review notes | Arithmetic (Howard) | AI rubric /16 and case result |
|---|---|---|---:|---:|---|---|---|
| T06 | 8, student | EF08MA04, EF07MA02 | 2 | 0 | problems found per review: 0 | All correct | 16/16 PASS · case PASS |
| T09 | 9, parent | EF09MA05 | 2 | 0 | problems found per review: 0 | All correct | 16/16 PASS · case PASS |
| T10 | 9, student | EF08MA04, EF09MA05 | 4 | 1 | problems found per review: 1 → 0 | All correct | 15/16 PASS · case FAIL |

Total: 8 calls, about 22,246 input and 14,682 output tokens (roughly US$ 0.38 at Opus 5.5 list prices).

**Decision.** All three final lessons clear 14/16 with no automatic failures. Two satisfy the [case requirements](lesson_plan_test_cases.md). Each lasts 15 minutes, uses age-appropriate PT-BR and accessible materials, sets a measurable objective and cites relevant BNCC codes. No personal details, unsafe instructions or fabricated sources found. A false verification flag reflects licensing status. T01 and T04 remain inconclusive. AC-11 and AC-12 remain open for human review and the incomplete sample.

## Against the pilot findings

| Case | Pilot finding | In this rerun |
|---|---|---|
| T06 | A formatted 10% cell divided by 100 again | Uses `=B2*C2` and says a cell showing 10% already holds 0,1. Question 3 asks why `/100` would be wrong. |
| T09 | "o resultado precisa ficar perto das taxas usadas" | Rule gone. Net rate checked on the starting price (100 × 0,99 = 99). Question 2 covers +50% then −50% (−25%). |
| T10 | 20% "slightly more than one fifth"; 0,99 given as the rate | "20% é exatamente um quinto"; "O fator 0,99 não é a taxa", net −1%. No ENEM frequency claim. |

**Still missing in T10:** the comparison of competing offers (20% then 10% vs 30% off on R$ 100 → 72 vs 70). The server only receives the topic "Porcentagens no ENEM", so the case's expectation never reaches the model. A content gap, not a math error.

**The review caught a new error in T10.** First draft, step 1: "o desconto tem que ser menor que a metade do preço", stated as if always true (false for a 60% discount). The rewrite made it conditional ("como 20% é menos que 50%…"), and the second review found nothing.

## T06 · Porcentagem na planilha: descontos e reajustes

*Gerado e conferido por IA a partir da BNCC. Revise antes de usar.*  
Sources: BNCC EF08MA04, BNCC EF07MA02 · sources_verified: false

**Objetivo.** Você vai montar uma planilha (no papel ou no celular) para achar uma parte percentual de um preço, explicar a fórmula e conferir se a resposta faz sentido. A aula também retoma algo do 7º ano: decidir quando somar ou subtrair essa parte do preço. É uma revisão rápida para deixar a base firme.

**1. O que é porcentagem** (3 min)  
Nesta aula, a porcentagem é sempre escrita com o símbolo: 20%. Isso quer dizer 20 de cada 100, ou seja, 20/100. 20% é exatamente um quinto (1/5). Exemplo: 20% de R$ 50 é 50 × 20 / 100 = R$ 10. Confira pelo quinto: 50 / 5 = R$ 10. Mesmo resultado!

**2. Desenhe a planilha no papel** (5 min)  
Faça uma tabela com colunas A, B, C, D e E. Na linha 1 escreva: A = Produto, B = Preço (R$), C = Desconto, D = Valor do desconto, E = Preço final. Linha 2: Caderno, 20, 10%. Linha 3: Mochila, 80, 25%. Na planilha, uma célula que mostra 10% já guarda 0,1. Por isso a fórmula em D2 é =B2*C2. Não divida por 100 de novo! Caderno: 20 × 10 / 100 = R$ 2. Mochila: 80 × 25 / 100 = R$ 20.

**3. Somar ou subtrair?** (4 min)  
Desconto: o preço cai, então subtraia. Em E2 escreva =B2-D2. Caderno: 20 - 2 = R$ 18. Mochila: 80 - 20 = R$ 60. Reajuste (aumento): o preço sobe, então some. Exemplo: um pacote de arroz de R$ 30 com reajuste de 10% sobe R$ 3 e passa a custar 30 + 3 = R$ 33. Na planilha, a fórmula seria =B2+D2.

**4. A resposta faz sentido?** (3 min)  
Sempre faça uma estimativa. 25% é exatamente um quarto (1/4). Então o desconto da mochila deve ser 80 / 4 = R$ 20. Bateu! Outras dicas: o desconto nunca é maior que o preço, e com desconto o preço final fica menor que o preço inicial. Se der algo estranho, revise a fórmula.

**Em casa.** Invente um desafio: escolha 3 produtos da sua casa ou de um folheto de mercado, com preços simples em reais. Monte a planilha no papel (ou num app de planilha no celular, se tiver). Dê um desconto a dois produtos e um reajuste ao terceiro. Use =B2*C2 para o valor e =B2-D2 ou =B2+D2 para o preço final. No fim, escreva uma frase explicando a fórmula e uma estimativa que confirme cada resposta.

**Para conferir.**

- Na planilha, B2 tem 60 e C2 mostra 15%. Que valor aparece em D2 com a fórmula =B2*C2? → R$ 9
- Uma blusa de R$ 50 tem reajuste de 20%. Qual é o novo preço? → R$ 60
- Se C2 mostra 10%, por que não usar =B2*C2/100? → Porque a célula que mostra 10% já guarda 0,1. Dividir por 100 de novo daria um valor 100 vezes menor, e a resposta não faria sentido.

**Review notes.**

- Review 1: no problems.

**AI-assisted rubric:** Q1 2 · Q2 2 · Q3 2 · Q4 2 · Q5 2 · Q6 2 · Q7 2 · Q8 2 · Total 16/16 — PASS

**T06 · Case PASS.** EF08MA04 with EF07MA02 review. The formatted cell stores 0.1, so multiplying by 20 yields 2. The two final prices are 18 and 60. The increase gives 33. Answers 9 and 60 and the double-division explanation are correct. The paper route, estimate and independent task meet the student objective. Optional precision: specify positive prices and discounts above 0% and at most 100% for the final comparison.

## T09 · Sobe 10%, desce 10%: o preço volta ao mesmo?

*Gerado e conferido por IA a partir da BNCC. Revise antes de usar.*  
Sources: BNCC EF09MA05 · sources_verified: false

**Objetivo.** Entender que, em duas mudanças de preço seguidas, a segunda porcentagem é calculada sobre o preço novo. Também descobrir a taxa única que dá o mesmo resultado das duas mudanças. Neste plano, toda taxa é escrita com o símbolo % (10%, 20%), e o multiplicador é escrito como número decimal (1,1 ou 0,9).

**1. A pergunta** (3 min)  
Pegue papel e lápis. Pergunte: uma blusa custa R$ 100. A loja aumenta o preço em 10%. Depois dá um desconto de 10%. A blusa volta a custar R$ 100? Deixe a criança dar um palpite e anotar no papel. Não diga a resposta ainda.

**2. Calcule passo a passo** (5 min)  
Primeira mudança: 10% de R$ 100 é R$ 10. O preço sobe para R$ 110. Agora a base mudou: o preço novo é R$ 110. Segunda mudança: 10% de R$ 110 é R$ 11. O preço cai para R$ 99. Então o preço não voltou a R$ 100. Ficou R$ 1 mais barato. Confira com a criança o palpite do começo.

**3. A taxa única** (5 min)  
Subir 10% é multiplicar por 1,1. Descer 10% é multiplicar por 0,9. Atenção: 1,1 é o multiplicador, não a taxa. Juntando as duas mudanças: 1,1 × 0,9 = 0,99. Compare 0,99 com 1: 0,99 − 1 = −0,01, ou seja, −1%. A taxa única é uma queda de 1%. Para conferir, aplique ao preço inicial: R$ 100 × 0,99 = R$ 99. É o mesmo resultado do passo anterior. Se tiver planilha no celular, você também pode usar: em A2 escreva 100, em B2 escreva 10% e em C2 escreva -10%. Em D2 coloque =A2*(1+B2)*(1+C2) e em E2 coloque =(1+B2)*(1+C2)-1, com formato de porcentagem. Uma célula que mostra 10% já guarda 0,1, então não divida por 100 de novo.

**4. Resumo** (2 min)  
Peça para a criança dizer com as próprias palavras: em cada mudança, a porcentagem é calculada sobre o preço novo. Para achar a taxa única, multiplique os multiplicadores e subtraia 1. Depois confira sempre aplicando a taxa ao preço inicial.

**Em casa.** Um tênis custa R$ 200. O preço sobe 20% e depois tem um desconto de 25%. Calcule no papel, recalculando a base a cada passo. Respostas para conferir: 20% de R$ 200 é R$ 40 (20% é exatamente um quinto), e o preço sobe para R$ 240. Depois, 25% de R$ 240 é R$ 60 (25% é exatamente um quarto), e o preço cai para R$ 180. Os multiplicadores dão 1,2 × 0,75 = 0,9, então a taxa única é −10%. Conferindo: R$ 200 × 0,9 = R$ 180.

**Para conferir.**

- Um caderno custa R$ 50. O preço sobe 10% e depois desce 10%. Qual é o preço final? → R$ 49,50
- Um preço sobe 50% e depois cai 50%. Qual é a taxa única que dá o mesmo resultado? → -25%
- No exemplo da blusa, por que o desconto de 10% vale R$ 11, e não R$ 10? → Porque o desconto é calculado sobre o preço novo, R$ 110, e não sobre os R$ 100 do começo.

**Review notes.**

- Review 1: no problems.

**AI-assisted rubric:** Q1 2 · Q2 2 · Q3 2 · Q4 2 · Q5 2 · Q6 2 · Q7 2 · Q8 2 · Total 16/16 — PASS

**T09 · Case PASS.** EF09MA05. The parent invites a prediction before showing 100 → 110 → 99. The signed spreadsheet inputs give −1%. Homework 200 → 240 → 180 gives −10%. The checks give 49.50, −25% and the correct explanation for the new base. Restating the method in the learner’s own words checks understanding.

## T10 · Porcentagens: parte de um total, duas mudanças de preço e taxa única

*Gerado e conferido por IA a partir da BNCC. Revise antes de usar.*  
Sources: BNCC EF09MA05, BNCC EF08MA04 · sources_verified: false

**Objetivo.** Você vai calcular uma parte percentual de um preço, aplicar duas mudanças seguidas e descobrir a taxa única que dá o mesmo resultado. A primeira parte revisa uma ideia do 8º ano. Ela serve de base para o resto da aula.

**1. Parte de um total (revisão)** (4 min)  
Nesta aula, a porcentagem é sempre escrita com o símbolo, como 10% ou 20%. Para fazer a conta, 10% vira 10 ÷ 100 = 0,1. Exemplo: uma camiseta custa R$ 50 e tem 20% de desconto. 20% é exatamente um quinto. Então 20% de R$ 50 é 50 ÷ 5 = R$ 10. Você paga 50 − 10 = R$ 40. Confira se faz sentido: como 20% é menos que 50%, o desconto tem que ser menor que a metade do preço, e R$ 10 é menor que R$ 25. Faça a conta no papel.

**2. Duas mudanças seguidas** (6 min)  
Um tênis custa R$ 200. Primeiro sobe 10%. Ele passa a custar 200 × 1,1 = R$ 220. Agora a base é R$ 220, não mais R$ 200. Depois cai 10%. 10% de 220 é R$ 22. O preço fica 220 − 22 = R$ 198. Multiplique os fatores: 1,1 × 0,9 = 0,99. O fator 0,99 não é a taxa. A taxa única é 0,99 − 1 = −0,01, ou seja, −1%. Confira aplicando ao preço inicial: 200 × 0,99 = R$ 198. Bate! Subir 10% e cair 10% não volta ao preço inicial, porque a base mudou.

**3. Na planilha (ou no papel)** (5 min)  
Se tiver um app de planilha no celular, digite 200 em A2, 10% em B2 e 10% em C2. Uma célula que mostra 10% já guarda 0,1. Por isso não divida por 100 de novo. Em D2, escreva =A2*(1+B2). Vai aparecer 220. Em E2, escreva =A2*(1+B2)*(1-C2). Vai aparecer 198. Em F2, escreva =(1+B2)*(1-C2)-1 e formate como porcentagem. Vai aparecer −1%. Sem planilha, faça as mesmas contas no papel. Depois invente seu próprio exemplo com duas mudanças de preço.

**Em casa.** Uma mochila custa R$ 80. Primeiro o preço sobe 25%, depois cai 20%. No papel: 1) calcule o preço depois do aumento (essa é a nova base); 2) calcule o preço final; 3) multiplique os fatores 1,25 × 0,8; 4) subtraia 1 para achar a taxa única em %; 5) confira aplicando essa taxa aos R$ 80 do começo.

**Para conferir.**

- Quanto é 20% de R$ 35, em reais? → 7
- Um produto de R$ 100 sobe 20% e depois cai 20%. Qual é o preço final, em reais? → 96
- Na pergunta anterior, qual é a taxa única que dá o mesmo resultado? → -4%

**Review notes.**

- Review 1, Passo 1 (Parte de um total), frase de conferência: A regra "o desconto tem que ser menor que a metade do preço" aparece sem condição e parece valer para qualquer desconto. Isso é falso: um desconto de 60% é maior que a metade do preço. A conferência só funciona aqui porque 20% é menor que 50%. Suggested fix: “Confira se faz sentido: como 20% é menos que 50%, o desconto tem que ser menor que a metade do preço, e R$ 10 é menor que R$ 25.”
- Review 2: no problems.

**AI-assisted rubric:** Q1 2 · Q2 2 · Q3 2 · Q4 2 · Q5 2 · Q6 1 · Q7 2 · Q8 2 · Total 15/16 — PASS

**T10 · Case FAIL, rubric PASS.** EF09MA05 with EF08MA04 review. Score the corrected final version only. 20% is exactly one fifth. The sequence 200 → 220 → 198 gives −1%. Homework 80 → 100 → 80 gives 0%. Answers 7, 96 and −4% are correct. Q6 loses one point because practice omits choosing between competing offers. The original topic does not specify that decision. Keep this test open. Suggested topic within 80 characters: `ENEM: compare descontos de 20% e depois 10% com 30% à vista`. For R$ 100 the prices are 72 and 70. Ask independently about R$ 200 (144 and 140) and require a justification. No new call was made.
