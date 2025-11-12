<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Contactos CRUD</title>
    <script>
        async function fetchContacts(search = "") {
            const params = new URLSearchParams();
            params.append("action", "read");
            params.append("search", search);

            const res = await fetch("crud.jsp", {
                method: "POST",
                headers: { "Content-Type": "application/x-www-form-urlencoded" },
                body: params.toString()
            });

            if (!res.ok) {
                console.error("Server error:", res.statusText);
                return;
            }

            const data = await res.json();
            const tbody = document.querySelector("#contactsTable tbody");
            tbody.innerHTML = "";

            data.forEach(contact => {
                const tr = document.createElement("tr");
                tr.innerHTML = `
                    <td>${contact.clave}</td>
                    <td>${contact.nombre}</td>
                    <td>${contact.telefono}</td>
                    <td>${contact.direccion}</td>
                    <td>
                        <button onclick="editContact('${contact.clave}', '${contact.nombre}', '${contact.telefono}', '${contact.direccion}')">Editar</button>
                        <button onclick="deleteContact('${contact.clave}')">Eliminar</button>
                    </td>
                `;
                tbody.appendChild(tr);
            });
        }

        async function saveContact() {
            const clave = document.getElementById("clave").value;
            const nombre = document.getElementById("nombre").value;
            const telefono = document.getElementById("telefono").value;
            const direccion = document.getElementById("direccion").value;

            const existingRow = [...document.querySelectorAll("#contactsTable tbody tr")]
                .some(row => row.cells[0].innerText === clave);

            const params = new URLSearchParams();
            params.append("action", existingRow ? "update" : "create");
            params.append("clave", clave);
            params.append("nombre", nombre);
            params.append("telefono", telefono);
            params.append("direccion", direccion);

            const res = await fetch("crud.jsp", {
                method: "POST",
                headers: { "Content-Type": "application/x-www-form-urlencoded" },
                body: params.toString()
            });

            if (!res.ok) {
                console.error("Server error:", res.statusText);
                return;
            }

            document.getElementById("clave").value = "";
            document.getElementById("nombre").value = "";
            document.getElementById("telefono").value = "";
            document.getElementById("direccion").value = "";

            fetchContacts();
        }

        async function deleteContact(clave) {
            if (!confirm("¿Seguro que deseas eliminar este contacto?")) return;

            const params = new URLSearchParams();
            params.append("action", "delete");
            params.append("clave", clave);

            const res = await fetch("crud.jsp", {
                method: "POST",
                headers: { "Content-Type": "application/x-www-form-urlencoded" },
                body: params.toString()
            });

            if (!res.ok) {
                console.error("Server error:", res.statusText);
                return;
            }

            fetchContacts();
        }

        function editContact(clave, nombre, telefono, direccion) {
            document.getElementById("clave").value = clave;
            document.getElementById("nombre").value = nombre;
            document.getElementById("telefono").value = telefono;
            document.getElementById("direccion").value = direccion;
        }

        document.addEventListener("DOMContentLoaded", () => {
            fetchContacts();
            document.getElementById("search").addEventListener("input", (e) => {
                fetchContacts(e.target.value);
            });
        });
    </script>
</head>
<body>
    <h1>Gestión de Contactos</h1>

    <input type="text" id="search" placeholder="Buscar por nombre">

    <table id="contactsTable" border="1">
        <thead>
            <tr>
                <th>Clave</th>
                <th>Nombre</th>
                <th>Teléfono</th>
                <th>Dirección</th>
                <th>Acciones</th>
            </tr>
        </thead>
        <tbody></tbody>
    </table>

    <h2>Agregar / Editar Contacto</h2>
    <form onsubmit="event.preventDefault(); saveContact();">
        <label>Clave: <input type="text" id="clave" required></label><br>
        <label>Nombre: <input type="text" id="nombre" required></label><br>
        <label>Teléfono: <input type="text" id="telefono" required></label><br>
        <label>Dirección: <input type="text" id="direccion" required></label><br>
        <button type="submit">Guardar</button>
    </form>
</body>
</html>
