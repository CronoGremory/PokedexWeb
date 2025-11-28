<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="PokedexWeb.Default" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Pokédex Moderna</title>
    <link href="https://fonts.googleapis.com/css2?family=Fredoka:wght@400;600&family=Open+Sans:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />

    <style>
        :root {
            --pokedex-red: #D92525;
            --pokedex-dark: #8C0303;
            --screen-bg: #232323;
            --screen-text: #00FF9D; /* Verde terminal retro */
            --accent-blue: #22A6F2;
            --accent-yellow: #F2CB05;
        }

        body {
            font-family: 'Open Sans', sans-serif;
            background: linear-gradient(135deg, var(--pokedex-red) 0%, var(--pokedex-dark) 100%);
            margin: 0;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .pokedex-container {
            display: flex;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 20px 50px rgba(0,0,0,0.5);
            gap: 30px;
            max-width: 1200px;
            width: 90%;
            border: 1px solid rgba(255,255,255,0.2);
        }

        /* --- TÍTULO --- */
        h1, h2 {
            font-family: 'Fredoka', sans-serif;
            color: white;
            text-shadow: 2px 2px 0px rgba(0,0,0,0.3);
            margin-top: 0;
        }

        /* --- PANEL IZQUIERDO (LISTA) --- */
        .panel-left {
            flex: 1;
            display: flex;
            flex-direction: column;
        }

        .search-box {
            display: flex;
            gap: 10px;
            background: white;
            padding: 10px;
            border-radius: 50px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
            margin-bottom: 20px;
        }

        .form-control-search {
            border: none;
            outline: none;
            flex: 1;
            padding: 10px;
            font-size: 16px;
            border-radius: 50px;
        }

        .grid-wrapper {
            background: white;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: inset 0 0 20px rgba(0,0,0,0.1);
            height: 450px;
            overflow-y: auto;
        }

        /* GridView Styles */
        .mi-grid {
            width: 100%;
            border-collapse: collapse;
            font-size: 14px;
        }
        .mi-grid th {
            background-color: var(--screen-bg);
            color: white;
            padding: 15px;
            text-align: left;
            position: sticky;
            top: 0;
        }
        .mi-grid td {
            padding: 12px 15px;
            border-bottom: 1px solid #eee;
            color: #333;
        }
        .mi-grid tr:hover {
            background-color: #f1f1f1;
            cursor: pointer;
        }
        .mi-grid tr.selected-row {
            background-color: var(--accent-blue);
            color: white;
        }

        /* --- PANEL DERECHO (DATOS) --- */
        .panel-right {
            flex: 0 0 400px; /* Ancho fijo */
            background: var(--pokedex-red);
            border-radius: 15px;
            padding: 20px;
            box-shadow: inset -5px -5px 20px rgba(0,0,0,0.2);
            position: relative;
            border: 4px solid var(--pokedex-dark);
        }

        /* Decoración de arriba (Lentes) */
        .camera-lens {
            width: 50px;
            height: 50px;
            background: radial-gradient(circle at 30% 30%, #44d0ff, #005f9e);
            border-radius: 50%;
            border: 3px solid white;
            box-shadow: 0 0 15px #44d0ff;
            margin-bottom: 20px;
        }

        /* Pantalla Verde */
        .data-screen {
            background-color: var(--screen-bg);
            border-radius: 10px;
            padding: 20px;
            border: 4px solid #555;
            margin-bottom: 20px;
            box-shadow: inset 0 0 20px black;
        }

        .form-group {
            margin-bottom: 12px;
            display: flex;
            align-items: center;
        }

        .form-group label {
            color: var(--screen-text);
            font-family: 'Courier New', monospace;
            width: 90px;
            font-weight: bold;
            font-size: 14px;
        }

        .form-control-retro {
            background: transparent;
            border: none;
            border-bottom: 1px solid #555;
            color: white;
            font-family: 'Courier New', monospace;
            width: 100%;
            padding: 5px;
            outline: none;
            transition: 0.3s;
        }
        .form-control-retro:focus {
            border-bottom-color: var(--screen-text);
            background: rgba(255,255,255,0.05);
        }

        /* Botones de control */
        .control-pad {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
        }

        .btn {
            padding: 12px;
            border: none;
            border-radius: 8px;
            color: white;
            font-weight: bold;
            cursor: pointer;
            transition: transform 0.1s, box-shadow 0.2s;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            font-family: 'Fredoka', sans-serif;
            text-transform: uppercase;
            font-size: 12px;
        }

        .btn:hover { transform: translateY(-2px); box-shadow: 0 5px 15px rgba(0,0,0,0.3); }
        .btn:active { transform: translateY(0); }

        .btn-search { background: var(--accent-blue); border-radius: 50px; width: 50px; height: 50px; padding: 0; }
        .btn-save { background: #4CAF50; box-shadow: 0 4px 0 #2E7D32; }
        .btn-edit { background: #FF9800; box-shadow: 0 4px 0 #E65100; }
        .btn-delete { background: #F44336; box-shadow: 0 4px 0 #B71C1C; }
        .btn-clean { background: #607D8B; box-shadow: 0 4px 0 #37474F; }

        .alert-box {
            text-align: center;
            margin-bottom: 10px;
            font-weight: bold;
            text-shadow: 1px 1px 0 black;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="pokedex-container">
            
            <div class="panel-left">
                <h1><i class="fas fa-gamepad"></i> POKÉDEX WEB</h1>
                
                <asp:Label ID="lblMensaje" runat="server" CssClass="alert-box"></asp:Label>

                <div class="search-box">
                    <asp:TextBox ID="txtBuscar" runat="server" CssClass="form-control-search" placeholder="Buscar por Nombre o ID..."></asp:TextBox>
                    <asp:LinkButton ID="btnBuscar" runat="server" CssClass="btn btn-search" OnClick="btnBuscar_Click">
                        <i class="fas fa-search"></i>
                    </asp:LinkButton>
                </div>

                <div class="grid-wrapper">
                    <asp:GridView ID="gvPokedex" runat="server" CssClass="mi-grid" AutoGenerateColumns="False" 
                        DataKeyNames="Id" OnSelectedIndexChanged="gvPokedex_SelectedIndexChanged" GridLines="None">
                        <Columns>
                            <asp:BoundField DataField="Id" HeaderText="#" />
                            <asp:BoundField DataField="Nombre" HeaderText="NOMBRE" />
                            <asp:BoundField DataField="Tipo" HeaderText="TIPO" />
                            <asp:CommandField ShowSelectButton="True" ButtonType="Image" 
                                SelectImageUrl="https://img.icons8.com/ios-glyphs/30/000000/forward.png" HeaderText="VER" />
                        </Columns>
                        <SelectedRowStyle CssClass="selected-row" />
                    </asp:GridView>
                </div>
            </div>

            <div class="panel-right">
                <div class="camera-lens"></div>
                
                <h2 style="text-align:center; color:#333; margin-bottom:10px;">DATOS</h2>

                <div class="data-screen">
                    <div class="form-group">
                        <label>ID No.</label>
                        <asp:TextBox ID="txtId" runat="server" CssClass="form-control-retro"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>NOMBRE</label>
                        <asp:TextBox ID="txtNombre" runat="server" CssClass="form-control-retro"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>TIPO</label>
                        <asp:TextBox ID="txtTipo" runat="server" CssClass="form-control-retro"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>ALTURA</label>
                        <asp:TextBox ID="txtAltura" runat="server" CssClass="form-control-retro"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>PESO</label>
                        <asp:TextBox ID="txtPeso" runat="server" CssClass="form-control-retro"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>HABILIDAD</label>
                        <asp:TextBox ID="txtHabilidad" runat="server" CssClass="form-control-retro"></asp:TextBox>
                    </div>
                </div>

                <div class="control-pad">
                    <asp:LinkButton ID="btnRegistrar" runat="server" CssClass="btn btn-save" OnClick="btnRegistrar_Click">
                        <i class="fas fa-save"></i> GUARDAR
                    </asp:LinkButton>
                    
                    <asp:LinkButton ID="btnModificar" runat="server" CssClass="btn btn-edit" OnClick="btnModificar_Click">
                        <i class="fas fa-pen"></i> EDITAR
                    </asp:LinkButton>
                    
                    <asp:LinkButton ID="btnLiberar" runat="server" CssClass="btn btn-delete" OnClick="btnLiberar_Click" OnClientClick="return confirm('¿Seguro que deseas liberar este Pokémon?');">
                        <i class="fas fa-trash"></i> LIBERAR
                    </asp:LinkButton>
                    
                    <asp:LinkButton ID="btnLimpiar" runat="server" CssClass="btn btn-clean" OnClick="btnLimpiar_Click">
                        <i class="fas fa-broom"></i> LIMPIAR
                    </asp:LinkButton>
                </div>
            </div>

        </div>
    </form>
</body>
</html>