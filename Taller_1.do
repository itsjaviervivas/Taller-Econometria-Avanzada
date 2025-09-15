*===============================================================================* 
* ECONOMETRIA AVANZADA 
* TALLER 1
* Profesor: 
/*
  Nombres: 
  Juan Valderrama - Código: 202525029
  Javier Vivas  - Código: 202225704
*/
*===============================================================================*

clear all // Esto borra la memoria de Stata para comenzar de cero.
cls // sto elimina el contenido de la ventana de resultados. 
cap log close // // Crear un archivo .Log

cd "C:\Users\MAFE\Desktop\MayeSantico\Maestria\UNIANDES\Segundo semestre\Cursos\Econometria\Talleres\Taller 1" // Directorio de la carpeta general del proyecto

global Bases "Bases"
global Log "Log"


log using "${Log}/Informe Taller 1.log", replace

// Creacion variable de interes
use "${Bases}/colonial_trade.dta", clear
local Tvar "trade" 
br

sum `Tvar', 

local xstar "colony"
local rhs   "`xstar' lyim lyex ldist"

tempvar y
gen double `y' = ln(1 + 10*trade)
regress `y' colony lyim lyex ldist

display "a=1  b=" %9.4f _b[colony] "  se=" %9.4f _se[colony]

tempvar y
capture drop `y'
gen double `y' = .    // inicializa

matrix M = J(10,5,.)  // columnas: a b se ll ul
matrix colnames M = a b se ll ul

// se uso IA para optimizar el loop
forvalues a = 1/10 {
    replace `y' = ln(1 + (10^`a') * trade)
    regress `y' colony lyim lyex ldist 

    scalar beta = _b[colony]
    scalar se   = _se[colony]
    scalar ll   = beta - 1.96*se
    scalar ul   = beta + 1.96*se

    matrix M[`a',1] = `a'
    matrix M[`a',2] = beta
    matrix M[`a',3] = se
    matrix M[`a',4] = ll
    matrix M[`a',5] = ul
}

clear
svmat double M, names(col)
list, sepby(a)

tempfile coefdata_all
save `coefdata_all', replace

// se uso IA para mejor visualmente las graficas

twoway (rcap ll ul a) (connected b a, msymbol(O)), ///
    xscale(range(1 10)) xlabel(1(1)10) ///
    ytitle("Coef. de colony en ln(1+10^a·trade)") xtitle("a") ///
    title("Coef. vs. escala 10^a (IC 95%)") ///
    legend(order(2 "Beta" 1 "IC 95%") pos(6) ring(0))
