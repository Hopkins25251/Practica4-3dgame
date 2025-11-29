# Documentación del Proyecto: Juego de Plataformas 3D en Godot 4.5

**Alumno:** Santiago Lizarraga Hopkins  
**Materia:** Programación de Gráficos 3D, sección D02

Este documento detalla el proceso de desarrollo, la estructura del proyecto y la explicación del código para el juego de plataformas 3D.

## 1. Estructura del Proyecto

Se ha creado la siguiente estructura de carpetas para organizar el proyecto:

*   scenes/: Contiene todas las escenas del juego (.tscn).
    *   player/: Escena del jugador.
    *   enemies/: Escenas de los diferentes tipos de enemigos.
    *   items/: Escenas de objetos recolectables (monedas).
    *   ui/: Escenas de interfaz de usuario (Men� principal, HUD, Victoria, Game Over).
    *   levels/: Escenas de los niveles del juego.
*   models/: Aqu� se deben colocar los modelos 3D importados (KayKit Assets).
*   scripts/: Contiene todos los scripts GDScript (.gd).
*   materials/: Materiales y texturas personalizadas.

## 2. Controles y Mec�nicas

### Controles
*   **Movimiento**: W, A, S, D o Flechas.
*   **Saltar**: Barra Espaciadora.
*   **Correr (Sprint)**: Shift Izquierdo (Aumenta la velocidad de 5.0 a 9.0).
*   **C�mara**: Rat�n.
*   **Pausa**: ESC.

### Mec�nicas de Juego
*   **Objetivo**: Recolectar todas las monedas del nivel para ganar.
*   **Salud**: El jugador tiene 100 puntos de vida.
    *   Tocar un enemigo: -10 de vida.
    *   Recibir un disparo: -10 de vida.
    *   Caer al vacío (Y < -20): Muerte instantánea.
    *   Al llegar a 0 de vida o caer, se muestra la pantalla de Game Over.
*   **Invulnerabilidad**: Al recibir daño, el jugador es invulnerable brevemente y parpadea en rojo.

## 3. Explicaci�n del C�digo Relevante

### Controlador del Jugador (scripts/player.gd)
Este script maneja el movimiento del personaje en 3D.
*   **Movimiento**: Utiliza Input.get_vector para obtener la direcci�n de entrada y la transforma relativa a la c�mara.
*   **Sprint**: Al mantener presionado Shift, la velocidad aumenta y se reproduce la animaci�n de Running_A.
*   **Salto y Gravedad**: Aplica gravedad constante y permite saltar cuando is_on_floor() es verdadero.
*   **Animaciones**: Integra AnimationPlayer para Idle, Walk, Run y Jump.
*   **Da�o**: Gestiona la salud, el knockback al recibir da�o y la condici�n de derrota.

### Sistema de Monedas (scripts/coin.gd)
*   **Rotaci�n**: Hace girar la moneda constantemente en el eje Y.
*   **Detecci�n**: Usa la se�al ody_entered para detectar cuando el jugador toca la moneda. Llama a collect_coin() en el jugador y luego elimina la moneda con queue_free().

### Enemigos
Se han implementado comportamientos con IA b�sica:
1.  **Patrulla (enemy_patrol.gd)**: Se mueve entre una lista de puntos de ruta (waypoints) y rota suavemente hacia el siguiente punto.
2.  **Perseguidor (enemy_chaser.gd)**: Detecta al jugador dentro de un rango, rota hacia �l (eje Y) y se mueve para atacar.
3.  **Disparador (enemy_shooter.gd)**: Rota hacia el jugador y dispara proyectiles (projectile.gd) a intervalos regulares.
4.  **Proyectil (projectile.gd)**: Se mueve en l�nea recta a alta velocidad (20.0) y da�a al jugador al impactar.

### Interfaz de Usuario (scripts/hud.gd)
*   **HUD**: Muestra contador de monedas y barra de vida.
*   **Men�s**: Gestiona las pantallas de Victoria y Game Over.
*   **Pausa**: Permite pausar el juego con ESC y reanudar o salir al men� principal.
*   **Correcci�n de Bug**: Se asegura de despausar el �rbol de escenas (get_tree().paused = false) al volver al men� principal para evitar bloqueos.

## 4. Gu�a de Implementaci�n en Godot

### Configuraci�n del Jugador
1.  Crear una escena con CharacterBody3D como ra�z.
2.  A�adir CollisionShape3D (C�psula).
3.  A�adir MeshInstance3D (o importar modelo KayKit).
4.  A�adir un Node3D llamado CameraPivot y dentro una Camera3D.

### Configuraci�n de Niveles
1.  Usar MeshInstance3D para crear el suelo y plataformas.
2.  A�adir StaticBody3D y CollisionShape3D a cada plataforma.
3.  Arrastrar los modelos de KayKit desde la carpeta models/.
4.  Instanciar la escena del jugador y los enemigos.

## 5. Lista de Problemas Encontrados y Soluciones

1.  **Problema**: El rat�n no se captura al iniciar el juego.
    *   **Soluci�n**: Se a�adi� Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED) en el _ready() del jugador.

2.  **Problema**: Enemigos no miraban al jugador.
    *   **Soluci�n**: Se implement� look_at(player.global_position, Vector3.UP) restringiendo la rotaci�n al eje Y.

3.  **Problema**: Men� Principal congelado tras Victoria/Derrota.
    *   **Soluci�n**: Se forz� get_tree().paused = false antes de cambiar de escena en hud.gd.

4.  **Problema**: Proyectiles atravesaban al jugador.
    *   **Soluci�n**: Se conect� correctamente la se�al ody_entered y se ajustaron las m�scaras de colisi�n.

## 6. Assets Utilizados
Se utilizan los assets del paquete **KayKit Prototype Bits**:
*   **Personaje**: Dummy_Base.gltf.
*   **Monedas**: Coin_A.gltf.
*   **Plataformas**: Cube_Prototype_Large_A.gltf, Floor_Prototype.gltf.
*   **Enemigos**: Variaciones de color del Dummy.
