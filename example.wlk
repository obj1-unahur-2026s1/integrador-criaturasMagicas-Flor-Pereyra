object marcas {

	const recargos = #{
		"barry" -> 10,
		"sonora" -> 20,
		"tapena" -> 30
	}

	method recargoDe(marca) = recargos.get(marca)

}

class Instrumento {

	const marca
	var precioBase

	method marca() = marca

	method precioBase() = precioBase

	method nivelSonoroBase()

	method recargoFamilia()

	method nivelSonoro() = self.nivelSonoroBase()

	method recargoMarca() = marcas.recargoDe(marca)

	method precioVenta() = precioBase + self.montoRecargoMarca() + self.montoRecargoFamilia()

	method montoRecargoMarca() = precioBase * self.recargoMarca() / 100

	method montoRecargoFamilia() = precioBase * self.recargoFamilia() / 100

}

class Cuerda inherits Instrumento {

	override method nivelSonoroBase() = 80

	override method recargoFamilia() = 5

}

class Viento inherits Instrumento {

	const cantidadLlaves = 0

	override method nivelSonoroBase() = 100 + cantidadLlaves

	override method recargoFamilia() = 10

}

class Teclas inherits Instrumento {

	override method nivelSonoroBase() = 120

	override method recargoFamilia() = 15

}

class Percusion inherits Instrumento {

	override method nivelSonoroBase() = 150

	override method recargoFamilia() = 20

	override method montoRecargoFamilia() = super() * 2

}

class Tienda {

	const vidriera = #{}
	const deposito = #{}

	method vidriera() = vidriera

	method deposito() = deposito

	method agregarAVidriera(instrumento) {
		self.validarNoExistente(instrumento)
		vidriera.add(instrumento)
	}

	method agregarADeposito(instrumento) {
		self.validarNoExistente(instrumento)
		deposito.add(instrumento)
	}

	method validarNoExistente(instrumento) {
		if (self.todosLosInstrumentos().contains(instrumento))
			self.error("El instrumento ya se encuentra en la tienda.")
	}

	method todosLosInstrumentos() = vidriera + deposito

	method stockTotal() = self.todosLosInstrumentos().size()

	method instrumentoMasCaro() = self.todosLosInstrumentos().max({ instrumento => instrumento.precioVenta() })

	method instrumentosMuySonoros() = self.todosLosInstrumentos().filter({ instrumento => instrumento.nivelSonoro() > 100 })

	method valorTotalInventario() = self.todosLosInstrumentos().sum({ instrumento => instrumento.precioVenta() })

	method nivelSonoroPromedio() = self.todosLosInstrumentos().sum({ instrumento => instrumento.nivelSonoro() }) / self.stockTotal()

}