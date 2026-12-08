## Notación del diagrama de casos de uso

En el diagrama se usan cuatro tipos de líneas. Cada una tiene un significado distinto en UML.

| Símbolo | Nombre | Significado |
|---|---|---|
| Línea continua con punta abierta (→) | **Asociación** | Une un actor con un caso de uso. Indica que ese actor interactúa con esa función del sistema. |
| Línea continua con **punta de flecha hueca** (▷) | **Generalización (herencia)** | Indica que un actor hereda de otro. Todo lo que puede hacer el actor general también lo puede hacer el actor específico. |
| Línea discontinua con `<<include>>` | **Inclusión** | El caso de uso de origen **siempre** utiliza el caso de destino. |
| Línea discontinua con `<<extend>>` | **Extensión** | El caso de uso de origen añade un comportamiento **opcional** al caso de destino, solo en determinadas condiciones. |

### Por qué hay una flecha hueca

La flecha con punta hueca une al **Administrador** con el **Empleado** y representa una **generalización**. Significa que el Administrador es un tipo de Empleado: puede realizar todas las funciones del Empleado (iniciar sesión, cerrar sesión, consultar inventario, registrar salidas, cambiar el modo claro/oscuro) y además las funciones exclusivas de gestión.

Gracias a ello, no hace falta dibujar las mismas líneas dos veces: las funciones comunes se conectan solo con el Empleado. La punta hueca apunta al actor general (Empleado).

### Por qué las líneas de los actores son distintas

Las líneas entre actores y casos de uso son **asociaciones**: indican quién puede iniciar cada función.

- El **Empleado** se conecta con las funciones básicas: Iniciar sesión, Cerrar sesión, Cambiar modo claro/oscuro, Consultar inventario y Registrar salida de material.
- El **Administrador** se conecta con las funciones de gestión: materiales, categorías y proveedores, entradas de stock, historial, gastos, clientes, obras, presupuestos, usuarios y dashboard.

La restricción de que solo el Administrador pueda usar las funciones de gestión (RF-04) queda reflejada en que esos casos de uso solo están conectados a este actor.

### Relaciones `<<include>>`

El caso de uso base **siempre** ejecuta el incluido. La flecha sale del caso base y apunta al incluido.

- **Registrar salida de material** `<<include>>` **Actualizar stock**: cada salida resta unidades del stock (RF-12).
- **Registrar entrada de stock** `<<include>>` **Actualizar stock**: cada entrada suma unidades al stock (RF-12).

Se usa `include` porque "Actualizar stock" es una función común que se reutiliza y que nunca es opcional.

### Relaciones `<<extend>>`

El caso de uso que extiende añade un comportamiento **solo si se cumple una condición**. La flecha sale del caso que extiende y apunta al caso base.

- **Buscar material** extiende **Consultar inventario**: solo se busca si el usuario quiere filtrar el listado.
- **Mostrar alerta de stock bajo** extiende **Registrar salida de material**: solo aparece si, tras la salida, el stock queda por debajo del mínimo (RF-15).
- **Ver ficha de cliente** extiende **Gestionar clientes**: solo si se selecciona un cliente.
- **Comparar presupuesto y gasto real** extiende **Gestionar obras**: solo si se consulta una obra concreta.
- **Exportar presupuesto a PDF** extiende **Gestionar presupuestos**: solo si el administrador decide exportar.

### Cómo distinguir `include` de `extend`

| | `<<include>>` | `<<extend>>` |
|---|---|---|
| ¿Es obligatorio? | Sí, siempre se ejecuta | No, solo en ciertas condiciones |
| ¿Quién depende de quién? | El caso base depende del incluido | El caso que extiende depende del base |
| Dirección de la flecha | Del caso base al incluido | Del caso que extiende al caso base |
| Ejemplo | Registrar salida → Actualizar stock | Mostrar alerta → Registrar salida |

**Regla práctica:** si el caso base no puede completarse sin el otro, es `include`; si el otro solo se añade a veces, es `extend`.