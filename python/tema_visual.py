import pandas as pd
import panel as pn


CUSTOM_CSS = """
#header .bk-switch,
#header [class*="theme"],
#header button[title*="theme" i],
#header button[aria-label*="theme" i],
#header .pn-toggle-theme,
header .bk-switch,
header [class*="theme"] {
    display: none !important;
    visibility: hidden !important;
    width: 0 !important;
    height: 0 !important;
    overflow: hidden !important;
}
"""


def aplicar_tema_panel():
    pn.extension("tabulator", notifications=True, raw_css=[CUSTOM_CSS])


def _kpi_html(titulo, valor, cor="#0f4c81"):
    return f"""
    <div style="
        background: #ffffff;
        border: 1px solid #cbd5e1;
        border-top: 4px solid {cor};
        border-radius: 8px;
        padding: 12px 16px;
    ">
        <div style="font-size: 12px; color: #475569; font-weight: 600;">{titulo}</div>
        <div style="font-size: 24px; color: #0f172a; font-weight: 700; margin-top: 4px;">{valor}</div>
    </div>
    """


def _buscar_totais(engine):
    padrao = {
        "usuarios": "—",
        "voluntarios": "—",
        "instituicoes": "—",
        "vagas": "—",
        "inscricoes": "—",
    }
    if engine is None:
        return padrao
    try:
        totais = {}
        for tabela in ["usuarios", "voluntarios", "instituicoes", "vagas", "inscricoes"]:
            df = pd.read_sql_query(f"SELECT COUNT(*) AS total FROM {tabela}", engine)
            totais[tabela] = int(df["total"].iloc[0])
        return totais
    except Exception:
        return padrao


def envolver_em_template(abas, engine=None, titulo="Voluntariado Comunitário", intervalo_ms=2500):
    totais_iniciais = _buscar_totais(engine)

    card_usuarios = pn.pane.HTML(
        _kpi_html("Usuários", totais_iniciais["usuarios"], "#0f4c81"),
        sizing_mode="stretch_width",
        margin=(0, 6, 0, 6),
    )
    card_voluntarios = pn.pane.HTML(
        _kpi_html("Voluntários", totais_iniciais["voluntarios"], "#0d9488"),
        sizing_mode="stretch_width",
        margin=(0, 6, 0, 6),
    )
    card_instituicoes = pn.pane.HTML(
        _kpi_html("Instituições", totais_iniciais["instituicoes"], "#7c3aed"),
        sizing_mode="stretch_width",
        margin=(0, 6, 0, 6),
    )
    card_vagas = pn.pane.HTML(
        _kpi_html("Vagas", totais_iniciais["vagas"], "#d97706"),
        sizing_mode="stretch_width",
        margin=(0, 6, 0, 6),
    )
    card_inscricoes = pn.pane.HTML(
        _kpi_html("Inscrições", totais_iniciais["inscricoes"], "#4f46e5"),
        sizing_mode="stretch_width",
        margin=(0, 6, 0, 6),
    )

    kpis = pn.Row(
        card_usuarios,
        card_voluntarios,
        card_instituicoes,
        card_vagas,
        card_inscricoes,
        sizing_mode="stretch_width",
        margin=(8, 0, 14, 0),
    )

    def _atualizar_kpis():
        totais = _buscar_totais(engine)
        card_usuarios.object = _kpi_html("Usuários", totais["usuarios"], "#0f4c81")
        card_voluntarios.object = _kpi_html("Voluntários", totais["voluntarios"], "#0d9488")
        card_instituicoes.object = _kpi_html("Instituições", totais["instituicoes"], "#7c3aed")
        card_vagas.object = _kpi_html("Vagas", totais["vagas"], "#d97706")
        card_inscricoes.object = _kpi_html("Inscrições", totais["inscricoes"], "#4f46e5")

    try:
        cb_anterior = getattr(pn.state, "_kpi_callback", None)
        if cb_anterior is not None:
            cb_anterior.stop()
        pn.state._kpi_callback = pn.state.add_periodic_callback(_atualizar_kpis, period=intervalo_ms)
    except Exception:
        pass

    corpo = pn.Column(
        kpis,
        abas,
        sizing_mode="stretch_width",
        margin=(8, 16, 24, 16),
    )

    return pn.template.FastListTemplate(
        title=titulo,
        accent_base_color="#0f4c81",
        header_background="#0f4c81",
        theme_toggle=False,
        main=[corpo],
    )