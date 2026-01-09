


(() => {
    let win;
    let abrirPopup = false;
    async function consulta(url, body) {
        var respuesta = {
            inStatus: 500,
            msgStatus: 'Error al realizar la consulta',
            data: [],
            dataRequerida: [],
            dataNoSoportada: [],
            dataError: []
        };
        await fetch(url, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            redirect: 'follow',
            mode: 'cors',
            body: body
        })
            .then(async function (data) {
                if (data.redirected) {

                    respuesta = {
                        inStatus: 302,
                        msgStatus: 'Redireccionado',
                        url: data.url, data: [],
                        dataRequerida: [],
                        dataNoSoportada: [],
                        dataError: []
                    };
                } else {
                    respuesta = await data.json();
                }
                return respuesta;
            })
            .then(function (data) {
                window.jsOnEvent(JSON.stringify(data))
            })
            .catch(function (error) {
                window.jsOnEvent(
                    JSON.stringify(respuesta))

            });
    }

    async function abrirVentana(url) {
        new Promise(function (resolve, reject) {
            win = window.open(url, "Login",);

        });
    }
    window.postSesion = async (url, body) => {
        consulta(url, body);
    }
    window.abrirPopup = async (url) => {
        abrirPopup = true
        abrirVentana(url)
    }
    window.cerrarPoUp = async (url) => {
        if (abrirPopup) {
            win.close();
        }
    }
})();