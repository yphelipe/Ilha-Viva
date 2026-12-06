timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/pesca_tests.gd 2>&1 | tee "$RUNNER_TEMP/pesca.log"
grep -q M09_PESCA_OK "$RUNNER_TEMP/pesca.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/pesca.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/pecuaria_tests.gd 2>&1 | tee "$RUNNER_TEMP/pecuaria.log"
grep -q M09_PECUARIA_OK "$RUNNER_TEMP/pecuaria.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/pecuaria.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/chocar_tests.gd 2>&1 | tee "$RUNNER_TEMP/chocar.log"
grep -q M09_CHOCAR_OK "$RUNNER_TEMP/chocar.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/chocar.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/escala_tests.gd 2>&1 | tee "$RUNNER_TEMP/escala.log"
grep -q M09_ESCALA_OK "$RUNNER_TEMP/escala.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/escala.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/social_tests.gd 2>&1 | tee "$RUNNER_TEMP/social.log"
grep -q M10_SOCIAL_OK "$RUNNER_TEMP/social.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/social.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/agua_tests.gd 2>&1 | tee "$RUNNER_TEMP/agua.log"
grep -q M10_AGUA_OK "$RUNNER_TEMP/agua.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/agua.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/encomendas_tests.gd 2>&1 | tee "$RUNNER_TEMP/encomendas.log"
grep -q M11_ENCOMENDAS_OK "$RUNNER_TEMP/encomendas.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/encomendas.log"; then exit 1; fi
timeout 900 "$GODOT" --headless --path godot -s res://scripts/tests/longa_tests.gd 2>&1 | tee "$RUNNER_TEMP/longa.log"
grep -q M11_LONGA_OK "$RUNNER_TEMP/longa.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/longa.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/solo_tests.gd 2>&1 | tee "$RUNNER_TEMP/solo.log"
grep -q M12_SOLO_OK "$RUNNER_TEMP/solo.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/solo.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/ambiente_tests.gd 2>&1 | tee "$RUNNER_TEMP/ambiente.log"
grep -q M12_AMBIENTE_OK "$RUNNER_TEMP/ambiente.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/ambiente.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/audio_tests.gd 2>&1 | tee "$RUNNER_TEMP/audio.log"
grep -q M12_AUDIO_OK "$RUNNER_TEMP/audio.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/audio.log"; then exit 1; fi
timeout 60 "$GODOT" --headless --audio-driver Dummy --path godot -s res://scripts/tests/audio_cleanup_tests.gd 2>&1 | tee "$RUNNER_TEMP/audio_cleanup.log"
grep -q PF36_AUDIO_CLEANUP_OK "$RUNNER_TEMP/audio_cleanup.log"
if grep -E 'SCRIPT ERROR|Parse Error|ERROR:|ObjectDB.*leaked|resources still in use' "$RUNNER_TEMP/audio_cleanup.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/fogo_tests.gd 2>&1 | tee "$RUNNER_TEMP/fogo.log"
grep -q M13_FOGO_OK "$RUNNER_TEMP/fogo.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/fogo.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/oportunidades_tests.gd 2>&1 | tee "$RUNNER_TEMP/oportunidades.log"
grep -q M13_OPORTUNIDADES_OK "$RUNNER_TEMP/oportunidades.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/oportunidades.log"; then exit 1; fi
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/estacoes_tests.gd 2>&1 | tee "$RUNNER_TEMP/estacoes.log"
grep -q ESTACOES_OK "$RUNNER_TEMP/estacoes.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/estacoes.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/oportunidades2_tests.gd 2>&1 | tee "$RUNNER_TEMP/oportunidades2.log"
grep -q M14_OPORTUNIDADES_OK "$RUNNER_TEMP/oportunidades2.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/oportunidades2.log"; then exit 1; fi
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/prefs_tests.gd 2>&1 | tee "$RUNNER_TEMP/prefs.log"
grep -q M14_PREFS_OK "$RUNNER_TEMP/prefs.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/prefs.log"; then exit 1; fi
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/historia_tests.gd 2>&1 | tee "$RUNNER_TEMP/historia.log"
grep -q M14_HISTORIA_OK "$RUNNER_TEMP/historia.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/historia.log"; then exit 1; fi
python3 tools/escala_m15.py audit --strict
python3 tools/qa_interior_criterios.py --selftest
python3 tools/qa_interior_criterios.py --check
python3 tools/qa_piso_ruido.py --selftest
python3 tools/qa_piso_ruido.py --check
python3 tools/qa_corpo_consistencia.py --selftest
python3 tools/qa_corpo_consistencia.py --check
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/escala_ativos_tests.gd 2>&1 | tee "$RUNNER_TEMP/escala_ativos.log"
grep -q M15_ESCALA_OK "$RUNNER_TEMP/escala_ativos.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/escala_ativos.log"; then exit 1; fi
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/layout_tests.gd 2>&1 | tee "$RUNNER_TEMP/layout.log"
grep -q M15_LAYOUT_OK "$RUNNER_TEMP/layout.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/layout.log"; then exit 1; fi
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/povoado_tests.gd 2>&1 | tee "$RUNNER_TEMP/povoado.log"
grep -q M16_POVOADO_OK "$RUNNER_TEMP/povoado.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/povoado.log"; then exit 1; fi
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/atlas_tests.gd 2>&1 | tee "$RUNNER_TEMP/atlas.log"
grep -q M17_ATLAS_OK "$RUNNER_TEMP/atlas.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/atlas.log"; then exit 1; fi
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/reimplantacao_tests.gd 2>&1 | tee "$RUNNER_TEMP/reimplantacao.log"
grep -q M17_REIMPLANTACAO_OK "$RUNNER_TEMP/reimplantacao.log"
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/interiores_povoado_tests.gd 2>&1 | tee "$RUNNER_TEMP/interiores_povoado.log"
grep -q M18_INTERIORES_POVOADO_OK "$RUNNER_TEMP/interiores_povoado.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/interiores_povoado.log"; then exit 1; fi
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/feira_tests.gd 2>&1 | tee "$RUNNER_TEMP/feira.log"
grep -q M18_FEIRA_OK "$RUNNER_TEMP/feira.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/feira.log"; then exit 1; fi
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/previsao_tests.gd 2>&1 | tee "$RUNNER_TEMP/previsao.log"
grep -q M17_PREVISAO_OK "$RUNNER_TEMP/previsao.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/previsao.log"; then exit 1; fi
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/oclusao_tests.gd 2>&1 | tee "$RUNNER_TEMP/oclusao_t.log"
grep -q M18_OCLUSAO_TESTS_OK "$RUNNER_TEMP/oclusao_t.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/oclusao_t.log"; then exit 1; fi
node tools/pixellab_budget_m06.mjs --self-test | tee "$RUNNER_TEMP/guard.log"
grep -q '"failures": \[\]' "$RUNNER_TEMP/guard.log"
node tools/pixellab_budget_m06.mjs godot/design/pixellab_ledger.json
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/customizacao_matriz_tests.gd 2>&1 | tee "$RUNNER_TEMP/custom_matriz.log"
grep -q M18_CUSTOMIZACAO_MATRIZ_OK "$RUNNER_TEMP/custom_matriz.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/custom_matriz.log"; then exit 1; fi
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/reimplantacao.log"; then exit 1; fi
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/fauna_regional_tests.gd 2>&1 | tee "$RUNNER_TEMP/fauna_regional.log"
grep -q M15_FAUNA_REGIONAL_OK "$RUNNER_TEMP/fauna_regional.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/fauna_regional.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/gelo_tests.gd 2>&1 | tee "$RUNNER_TEMP/gelo.log"
grep -q M15_GELO_OK "$RUNNER_TEMP/gelo.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/gelo.log"; then exit 1; fi
timeout 600 "$GODOT" --headless --path godot -s res://scripts/tests/mundo_vivo_tests.gd 2>&1 | tee "$RUNNER_TEMP/mundo_vivo.log"
grep -q M09_MUNDO_VIVO_OK "$RUNNER_TEMP/mundo_vivo.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/mundo_vivo.log"; then exit 1; fi
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/servicos_tests.gd 2>&1 | tee "$RUNNER_TEMP/servicos.log"
grep -q M08_SERVICOS_OK "$RUNNER_TEMP/servicos.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/servicos.log"; then exit 1; fi
timeout 200 "$GODOT" --headless --path godot -s res://scripts/tests/acoes_tests.gd 2>&1 | tee "$RUNNER_TEMP/acoes.log"
grep -q M08_ACOES_OK "$RUNNER_TEMP/acoes.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/acoes.log"; then exit 1; fi
timeout 200 "$GODOT" --headless --path godot -s res://scripts/tests/melhorias_tests.gd 2>&1 | tee "$RUNNER_TEMP/melhorias.log"
grep -q M18_MELHORIAS_OK "$RUNNER_TEMP/melhorias.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/melhorias.log"; then exit 1; fi
timeout 200 "$GODOT" --headless --path godot -s res://scripts/tests/corpos_consistencia_tests.gd 2>&1 | tee "$RUNNER_TEMP/corpos_consistencia.log"
grep -q M18_CORPOS_CONSISTENCIA_OK "$RUNNER_TEMP/corpos_consistencia.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/corpos_consistencia.log"; then exit 1; fi
timeout 300 "$GODOT" --headless --path godot -s res://scripts/tests/ia_tests.gd 2>&1 | tee "$RUNNER_TEMP/ia.log"
grep -q M08_IA_OK "$RUNNER_TEMP/ia.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/ia.log"; then exit 1; fi
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/estados_tests.gd 2>&1 | tee "$RUNNER_TEMP/estados.log"
grep -q M07_ESTADOS_OK "$RUNNER_TEMP/estados.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/estados.log"; then exit 1; fi
timeout 120 "$GODOT" --headless --path godot -s res://scripts/tests/cutscene_tests.gd 2>&1 | tee "$RUNNER_TEMP/cutscene.log"
grep -q M07_CUTSCENES_OK "$RUNNER_TEMP/cutscene.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/cutscene.log"; then exit 1; fi
timeout 180 "$GODOT" --headless --path godot -- --smoke --campaign 2>&1 | tee "$RUNNER_TEMP/smoke_m06.log"
grep -q M06_SMOKE_OK "$RUNNER_TEMP/smoke_m06.log"
if grep -E 'SCRIPT ERROR|Parse Error' "$RUNNER_TEMP/smoke_m06.log"; then exit 1; fi
