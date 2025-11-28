using System;
using System.Collections.Generic;
using System.Data;
using MySql.Data.MySqlClient;

namespace PokedexWeb
{
    public partial class Default : System.Web.UI.Page
    {
        // Cadena de conexión a la base de datos MySQL local
        private string connectionString = "Server=localhost;Database=pokedex_db;Uid=root;Pwd=Cronos1234578910;";

        // Estructura para manejar los datos del Pokémon en memoria
        public struct Pokemon
        {
            public int Id { get; set; }
            public string Nombre { get; set; }
            public string Tipo { get; set; }
            public double Altura { get; set; }
            public double Peso { get; set; }
            public string Habilidad { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            // Validamos IsPostBack para evitar recargar la lista innecesariamente al hacer clic en botones
            if (!IsPostBack)
            {
                ActualizarVista();
            }
        }

        // --- SECCIÓN 2: ALTA DE INFORMACIÓN (CREATE) ---
        protected void btnRegistrar_Click(object sender, EventArgs e)
        {
            int id;
            double altura, peso;

            // Validación de tipos de datos antes de enviar a la BD
            if (!int.TryParse(txtId.Text, out id) || string.IsNullOrWhiteSpace(txtNombre.Text) ||
                !double.TryParse(txtAltura.Text, out altura) || !double.TryParse(txtPeso.Text, out peso))
            {
                MostrarMensaje("Datos inválidos. Revisa los campos numéricos.", true);
                return;
            }

            // Consulta SQL para insertar un nuevo registro
            string query = "INSERT INTO pokemones (Id, Nombre, Tipo, Altura, Peso, Habilidad, Activo) " +
                           "VALUES (@Id, @Nombre, @Tipo, @Altura, @Peso, @Habilidad, 1)";

            EjecutarComando(query, cmd =>
            {
                cmd.Parameters.AddWithValue("@Id", id);
                cmd.Parameters.AddWithValue("@Nombre", txtNombre.Text);
                cmd.Parameters.AddWithValue("@Tipo", txtTipo.Text);
                cmd.Parameters.AddWithValue("@Altura", altura);
                cmd.Parameters.AddWithValue("@Peso", peso);
                cmd.Parameters.AddWithValue("@Habilidad", txtHabilidad.Text);
            }, "Registrado con éxito");
        }

        // --- SECCIÓN 4: ACTUALIZACIÓN DE INFORMACIÓN (UPDATE) ---
        protected void btnModificar_Click(object sender, EventArgs e)
        {
            int id;
            double altura, peso;

            if (!int.TryParse(txtId.Text, out id) || !double.TryParse(txtAltura.Text, out altura) || !double.TryParse(txtPeso.Text, out peso))
            {
                MostrarMensaje("ID, Altura o Peso inválidos.", true);
                return;
            }

            // Consulta SQL para actualizar datos basados en el ID
            string query = "UPDATE pokemones SET Nombre = @Nombre, Tipo = @Tipo, Altura = @Altura, " +
                           "Peso = @Peso, Habilidad = @Habilidad WHERE Id = @Id";

            EjecutarComando(query, cmd =>
            {
                cmd.Parameters.AddWithValue("@Nombre", txtNombre.Text);
                cmd.Parameters.AddWithValue("@Tipo", txtTipo.Text);
                cmd.Parameters.AddWithValue("@Altura", altura);
                cmd.Parameters.AddWithValue("@Peso", peso);
                cmd.Parameters.AddWithValue("@Habilidad", txtHabilidad.Text);
                cmd.Parameters.AddWithValue("@Id", id);
            }, "Modificado correctamente");
        }

        // --- SECCIÓN 3: BAJA DE INFORMACIÓN (DELETE) ---
        protected void btnLiberar_Click(object sender, EventArgs e)
        {
            int id;
            if (!int.TryParse(txtId.Text, out id))
            {
                MostrarMensaje("Debes seleccionar un Pokémon o escribir un ID válido.", true);
                return;
            }

            // Se realiza un 'Soft Delete' cambiando el estado Activo a 0
            string query = "UPDATE pokemones SET Activo = 0 WHERE Id = @Id";

            EjecutarComando(query, cmd =>
            {
                cmd.Parameters.AddWithValue("@Id", id);
            }, "Pokémon liberado (eliminado)");
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            LimpiarCampos();
            MostrarMensaje("");
            ActualizarVista();
        }

        // --- SECCIÓN 5: CONSULTAS (READ) ---
        protected void btnBuscar_Click(object sender, EventArgs e)
        {
            string busqueda = txtBuscar.Text.ToLower();

            if (string.IsNullOrWhiteSpace(busqueda))
            {
                ActualizarVista();
                LimpiarCampos();
                return;
            }

            // Consulta SQL con filtro LIKE para nombre o coincidencia exacta de ID
            List<Pokemon> resultados = ObtenerPokemones("SELECT Id, Nombre, Tipo, Altura, Peso, Habilidad FROM pokemones " +
                                                        "WHERE Activo = 1 AND (LOWER(Nombre) LIKE @busqueda OR Id LIKE @busqueda)",
                                                        cmd => cmd.Parameters.AddWithValue("@busqueda", "%" + busqueda + "%"));

            gvPokedex.DataSource = resultados;
            gvPokedex.DataBind();

            // Si solo hay un resultado, llenamos el formulario automáticamente
            if (resultados.Count == 1)
            {
                CargarDatosEnFormulario(resultados[0]);
                MostrarMensaje("Pokémon encontrado.");
            }
            else
            {
                LimpiarCampos();
                MostrarMensaje($"Se encontraron {resultados.Count} coincidencias.");
            }
        }

        protected void gvPokedex_SelectedIndexChanged(object sender, EventArgs e)
        {
            // Recupera el ID seleccionado en el GridView
            int idSeleccionado = Convert.ToInt32(gvPokedex.SelectedDataKey.Value);

            List<Pokemon> resultado = ObtenerPokemones("SELECT Id, Nombre, Tipo, Altura, Peso, Habilidad FROM pokemones WHERE Id = @Id",
                                                       cmd => cmd.Parameters.AddWithValue("@Id", idSeleccionado));

            if (resultado.Count > 0)
            {
                CargarDatosEnFormulario(resultado[0]);
                MostrarMensaje("");
            }
        }

        // --- MÉTODOS AUXILIARES ---

        private void ActualizarVista()
        {
            // Carga inicial de todos los pokemones activos
            List<Pokemon> lista = ObtenerPokemones("SELECT Id, Nombre, Tipo, Altura, Peso, Habilidad FROM pokemones WHERE Activo = 1", null);
            gvPokedex.DataSource = lista;
            gvPokedex.DataBind();
        }

        // Método genérico para ejecutar consultas SELECT y devolver una lista
        private List<Pokemon> ObtenerPokemones(string query, Action<MySqlCommand> parameterizer)
        {
            List<Pokemon> lista = new List<Pokemon>();
            try
            {
                using (MySqlConnection conn = new MySqlConnection(connectionString))
                {
                    conn.Open();
                    using (MySqlCommand cmd = new MySqlCommand(query, conn))
                    {
                        if (parameterizer != null) parameterizer(cmd);

                        using (MySqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                lista.Add(new Pokemon
                                {
                                    Id = reader.GetInt32("Id"),
                                    Nombre = reader.GetString("Nombre"),
                                    Tipo = reader.IsDBNull(reader.GetOrdinal("Tipo")) ? "" : reader.GetString("Tipo"),
                                    Altura = reader.IsDBNull(reader.GetOrdinal("Altura")) ? 0 : reader.GetDouble("Altura"),
                                    Peso = reader.IsDBNull(reader.GetOrdinal("Peso")) ? 0 : reader.GetDouble("Peso"),
                                    Habilidad = reader.IsDBNull(reader.GetOrdinal("Habilidad")) ? "" : reader.GetString("Habilidad")
                                });
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                MostrarMensaje("Error al leer datos: " + ex.Message, true);
            }
            return lista;
        }

        // Método genérico para ejecutar INSERT, UPDATE y DELETE
        private void EjecutarComando(string query, Action<MySqlCommand> parameterizer, string mensajeExito)
        {
            try
            {
                using (MySqlConnection conn = new MySqlConnection(connectionString))
                {
                    conn.Open();
                    using (MySqlCommand cmd = new MySqlCommand(query, conn))
                    {
                        if (parameterizer != null) parameterizer(cmd);
                        cmd.ExecuteNonQuery();

                        MostrarMensaje(mensajeExito);
                        ActualizarVista();
                        LimpiarCampos();
                    }
                }
            }
            catch (MySqlException ex)
            {
                if (ex.Number == 1062) MostrarMensaje("Error: El ID ya existe.", true);
                else MostrarMensaje("Error SQL: " + ex.Message, true);
            }
            catch (Exception ex)
            {
                MostrarMensaje("Error: " + ex.Message, true);
            }
        }

        private void CargarDatosEnFormulario(Pokemon p)
        {
            txtId.Text = p.Id.ToString();
            txtNombre.Text = p.Nombre;
            txtTipo.Text = p.Tipo;
            txtAltura.Text = p.Altura.ToString();
            txtPeso.Text = p.Peso.ToString();
            txtHabilidad.Text = p.Habilidad;
        }

        private void LimpiarCampos()
        {
            txtId.Text = "";
            txtNombre.Text = "";
            txtTipo.Text = "";
            txtAltura.Text = "";
            txtPeso.Text = "";
            txtHabilidad.Text = "";
            gvPokedex.SelectedIndex = -1;
        }

        private void MostrarMensaje(string mensaje, bool esError = false)
        {
            lblMensaje.Text = mensaje;
            // Cambia el color del texto si es error (Amarillo para resaltar en fondo oscuro)
            lblMensaje.ForeColor = esError ? System.Drawing.Color.Yellow : System.Drawing.Color.White;
        }
    }
}