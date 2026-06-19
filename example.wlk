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












import tienda.*

describe "instrumentos" {

	var guitarra
	var trompeta
	var piano
	var tambor

	fixture {
		guitarra = new Cuerda(marca = "barry", precioBase = 1000)
		trompeta = new Viento(marca = "sonora", precioBase = 1000)
		piano = new Teclas(marca = "tapena", precioBase = 1000)
		tambor = new Percusion(marca = "barry", precioBase = 1000)
	}

	test "una cuerda tiene nivel sonoro 80" {
		assert.equals(80, guitarra.nivelSonoro())
	}

	test "un viento tiene nivel sonoro 100" {
		assert.equals(100, trompeta.nivelSonoro())
	}

	test "unas teclas tienen nivel sonoro 120" {
		assert.equals(120, piano.nivelSonoro())
	}

	test "una percusion tiene nivel sonoro 150" {
		assert.equals(150, tambor.nivelSonoro())
	}

	test "precio de venta de una cuerda con marca barry" {
		assert.equals(1150, guitarra.precioVenta())
	}

	test "precio de venta de un viento con marca sonora" {
		assert.equals(1300, trompeta.precioVenta())
	}

	test "precio de venta de unas teclas con marca tapena" {
		assert.equals(1450, piano.precioVenta())
	}

	test "precio de venta de una percusion duplica el recargo de familia" {
		assert.equals(1500, tambor.precioVenta())
	}

	test "instrumentos de distinta familia son polimorficos en nivel sonoro" {
		const instrumentos = [guitarra, trompeta, piano, tambor]
		assert.equals(450, instrumentos.sum({ i => i.nivelSonoro() }))
	}

}

describe "tienda" {

	var tienda
	var guitarra
	var trompeta
	var piano
	var tambor

	fixture {
		tienda = new Tienda()
		guitarra = new Cuerda(marca = "barry", precioBase = 1000)
		trompeta = new Viento(marca = "sonora", precioBase = 1500)
		piano = new Teclas(marca = "tapena", precioBase = 2000)
		tambor = new Percusion(marca = "barry", precioBase = 500)
	}

	test "agregar un instrumento a la vidriera lo incluye en la vidriera" {
		tienda.agregarAVidriera(guitarra)
		assert.that(tienda.vidriera().contains(guitarra))
	}

	test "agregar un instrumento al deposito lo incluye en el deposito" {
		tienda.agregarADeposito(trompeta)
		assert.that(tienda.deposito().contains(trompeta))
	}

	test "un instrumento no puede estar en vidriera y deposito a la vez" {
		tienda.agregarAVidriera(guitarra)
		assert.throwsException({ tienda.agregarADeposito(guitarra) })
	}

	test "el stock total suma vidriera y deposito" {
		tienda.agregarAVidriera(guitarra)
		tienda.agregarAVidriera(trompeta)
		tienda.agregarADeposito(piano)
		assert.equals(3, tienda.stockTotal())
	}

	test "el instrumento mas caro de la tienda" {
		tienda.agregarAVidriera(guitarra)
		tienda.agregarAVidriera(piano)
		tienda.agregarADeposito(tambor)
		assert.equals(piano, tienda.instrumentoMasCaro())
	}

	test "los instrumentos muy sonoros son los que superan 100 de nivel sonoro" {
		tienda.agregarAVidriera(guitarra)
		tienda.agregarAVidriera(piano)
		tienda.agregarADeposito(tambor)
		assert.equals(#{piano, tambor}, tienda.instrumentosMuySonoros())
	}

	test "el valor total del inventario suma el precio de venta de todos los instrumentos" {
		tienda.agregarAVidriera(guitarra)
		tienda.agregarADeposito(trompeta)
		assert.equals(guitarra.precioVenta() + trompeta.precioVenta(), tienda.valorTotalInventario())
	}

	test "el nivel sonoro promedio de la tienda" {
		tienda.agregarAVidriera(guitarra)
		tienda.agregarADeposito(trompeta)
		assert.equals((guitarra.nivelSonoro() + trompeta.nivelSonoro()) / 2, tienda.nivelSonoroPromedio())
	}

	test "modificar el precio base de un instrumento afecta su precio de venta" {
		tienda.agregarAVidriera(guitarra)
		guitarra.precioBase(2000)
		assert.equals(2300, guitarra.precioVenta())
	}

	test "una coleccion heterogenea de instrumentos responde nivel sonoro polimorficamente" {
		tienda.agregarAVidriera(guitarra)
		tienda.agregarAVidriera(trompeta)
		tienda.agregarADeposito(piano)
		tienda.agregarADeposito(tambor)
		assert.equals(450, tienda.todosLosInstrumentos().sum({ i => i.nivelSonoro() }))
	}

}
