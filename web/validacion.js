(() => {
    let popup;

    window.abrirNuevaPagina = (url) => {
        popup = window.open(url, "MiPopup");
        if (!popup) return;
    };

    // Agregar el listener para mensajes
    window.addEventListener('message', (event) => {
        const data = event.data;
        if (!data) return;

        // Verificar si es un archivo que manda la hija
        if (data.type === 'VALIDATION') {
            const { ok, data: dataValidacion } = data

            window.jsOnEvent(JSON.stringify({
                ok, // solo falso cuando da un 400 
                data: dataValidacion // siempre valida tu match_general
            }))
        }
        console.log('Mensaje recibido del hijo:', data);
    });
})();
