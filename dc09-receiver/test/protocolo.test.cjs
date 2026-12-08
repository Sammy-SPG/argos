const assert = require("node:assert/strict");
const { test } = require("node:test");
const { crearAck, extraerTrama, interpretarEvento, leerTrama } = require("../dist/protocolo");

// Trama SIA-DCS generada con el Playground de SDN, independiente del receptor de Argos.
const alarma = Buffer.from(
  '\n91A5004d"SIA-DCS"0001L1234#080027E62A64[#080027E62A64|Nri1/BA001]_01:38:49,10-23-2026\r',
);

test("espera una trama completa aunque llegue dividida en distintos bloques", () => {
  for (let longitud = 0; longitud < alarma.length; longitud++) {
    assert.equal(extraerTrama(alarma.subarray(0, longitud)), undefined);
  }
  assert.deepEqual(extraerTrama(alarma), alarma);
});

test("devuelve una sola trama cuando llegan dos juntas", () => {
  const bloque = Buffer.concat([alarma, alarma]);
  const primera = extraerTrama(bloque);
  assert.deepEqual(primera, alarma);
  assert.deepEqual(extraerTrama(bloque.subarray(primera.length)), alarma);
});

test("interpreta la alarma y devuelve un ACK con la cuenta y secuencia originales", () => {
  const mensaje = leerTrama(alarma);
  assert.deepEqual(interpretarEvento(mensaje), {
    calificador: "N",
    particion: "1",
    codigo: "BA",
    referencia: "001",
  });
  assert.equal(mensaje.marcaTiempo, "01:38:49,10-23-2026");
  assert.equal(crearAck(mensaje).toString(), '\nEA0C001D"ACK"0001L1234#080027E62A64[]\r');
});

test("rechaza una trama alterada y una longitud incorrecta", () => {
  const alterada = Buffer.from(alarma.toString().replace("BA001", "BA002"));
  assert.throws(() => leerTrama(alterada), /CRC incorrecto/);
  const longitudIncorrecta = Buffer.from(alarma.toString().replace("004d", "004c"));
  assert.throws(() => leerTrama(longitudIncorrecta), /Longitud o fin de trama incorrectos/);
});
