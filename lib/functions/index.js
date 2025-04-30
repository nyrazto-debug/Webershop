const functions = require("firebase-functions");
const admin = require("firebase-admin");
const moment = require("moment-timezone");

admin.initializeApp();

exports.recordatorioCitas = functions.pubsub
  .schedule("every 5 minutes")
  .timeZone("America/Tegucigalpa") // Cambia a tu zona horaria si es necesario
  .onRun(async (context) => {
    const now = moment();
    const limite = moment().add(30, "minutes");

    const tiendasSnapshot = await admin.firestore().collection("tiendas").get();

    for (const tiendaDoc of tiendasSnapshot.docs) {
      const tiendaId = tiendaDoc.id;

      const empleadosSnapshot = await admin
        .firestore()
        .collection("tiendas")
        .doc(tiendaId)
        .collection("empleados")
        .get();

      for (const empleadoDoc of empleadosSnapshot.docs) {
        const citasSnapshot = await admin
          .firestore()
          .collection("tiendas")
          .doc(tiendaId)
          .collection("empleados")
          .doc(empleadoDoc.id)
          .collection("citas")
          .where("estado", "==", "pendiente")
          .get();

        for (const citaDoc of citasSnapshot.docs) {
          const cita = citaDoc.data();
          const fechaHora = moment.tz(`${cita.fecha} ${cita.hora}`, "YYYY-MM-DD HH:mm", "America/Tegucigalpa");

          if (fechaHora.isBetween(now, limite)) {
            const clienteId = cita.clienteId;
            const clienteSnap = await admin.firestore().collection("clientes").doc(clienteId).get();
            const token = clienteSnap.get("fcmToken");

            if (token) {
              const payload = {
                notification: {
                  title: "¡Tu cita está por comenzar!",
                  body: `Tu cita en ${cita.tiendaNombre} con ${cita.empleadoNombre} es a las ${cita.hora}.`,
                },
              };

              await admin.messaging().sendToDevice(token, payload);
              console.log(`Notificación enviada a ${clienteId}`);
            }
          }
        }
      }
    }

    return null;
  });
