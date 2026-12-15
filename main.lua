local WIDTH, HEIGHT = 1200, 650
local CENTER_CIRCLE_RADIUS = 90
--jugadores uwu
local player1 = {
  x = 0,
  y = 0,
  radius =24,
  speed = 260,
  color = {0.91, 0.29, 0.6},
  keys = { left = "a", right = "d", up = "w", down = "s"}
}

local player2 = {
  x = 0,
  y = 0,
  radius = 24,
  speed = 260,
  color = { 0.2, 0.72, 0.95 },
  keys = { left = "j", right = "l", up = "i", down = "k" }
}
--bolita
local ball = {
  x = 0,
  y = 0,
  radius = 18,
  vx = 0,
  vy = 0,
  friction = 4.0,
  color = { 1, 1, 1,}
}
--los jugadores afuera del centro
local function resetPositions()
  local midX = WIDTH * 0.5
  local midY = HEIGHT * 0.5
  local offsetFromCircle = CENTER_CIRCLE_RADIUS + player1.radius + 70

  player1.x = midX - offsetFromCircle
  player1.y = midY - 45

  player2.x = midX + offsetFromCircle
  player2.y = midY + 45
  ball.x = midX
  ball.y = midY
  ball.vx = 0
  ball.vy = 0
end
--Mantener dentro de la pantalla y rebotar
local function clampToScreen(entity)
  -- Izquierda y derecha
  if entity.x - entity.radius < 0 then
    entity.x = entity.radius
    if entity.vx then entity.vx = -entity.vx * 0.7 end
  elseif entity.x + entity.radius > WIDTH then
    entity.x = WIDTH - entity.radius
    if entity.vx then entity.vx = -entity.vx * 0.7 end
  end

  if entity.y - entity.radius < 0 then
    entity.y = entity.radius
    if entity.vy then entity.vy = -entity.vy * 0.7 end
  elseif entity.y + entity.radius > HEIGHT then
    entity.y = HEIGHT - entity.radius
    if entity.vy then entity.vy = -entity.vy * 0.7 end
  end
end
--funcion para que se muevan las bolas
local function movePlayer(p, dt)
  local dx, dy = 0, 0
  if love.keyboard.isDown(p.keys.left) then dx = dx - 1 end
  if love.keyboard.isDown(p.keys.right) then dx = dx + 1 end
  if love.keyboard.isDown(p.keys.up) then dy = dy - 1 end
  if love.keyboard.isDown(p.keys.down) then dy = dy + 1 end


  if dx ~= 0 and dy ~= 0 then
    local inv = 1 / math.sqrt(2)
    dx =dx * inv
    dy =dy * inv
  end

  p.x = p.x + dx * p.speed * dt
  p.y = p.y + dy * p.speed * dt
  clampToScreen(p)
end

--resuelve choque entre el p1 y la bola
--kickspeed es si > 0, impulsa a bla en la direccion del golpe
--share overlap es true a,nps se separan por igual
local function resolveCircleCollision(a, b, kickSpeed, shareOverLap)
  local dx = b.x -a.x
  local dy = b.y -a.y
  local dist = math.sqrt(dx * dx + dy * dy)
  local minDist = a.radius + b.radius

  if dist < minDist and dist > 0 then
    local nx = dx / dist
    local ny = dy / dist
    local overlap= minDist - dist

    if shareOverLap then
      a.x = a.x - nx * (overlap * 0.5)
      a.y = a.y - ny * (overlap * 0.5)
      b.x = b.x + nx * (overlap * 0.5)
      b.y = b.y + ny * (overlap * 0.5)
      clampToScreen(a)
      clampToScreen(b)
    else
      b.x = b.x + nx * overlap
      b.y = b.y + ny * overlap
    end

    if kickSpeed and kickSpeed > 0 and b.vx and b.vy then
      b.vx = nx * kickSpeed
      b.vy = ny * kickSpeed
    end
  end
end

function love.load()
  love.window.setMode(WIDTH, HEIGHT)
  resetPositions()
end

function love.update(dt)
  movePlayer(player1, dt)
  movePlayer(player2, dt)

  --evite que se superpongan los jugadores
  resolveCircleCollision(player1, player2, 0, true)
  --colisiones de cada jugador con la bola
  local kickPower = 367
  resolveCircleCollision(player1, ball, kickPower, false)
  resolveCircleCollision(player2, ball, kickPower, false)

  -- mover bola y ponerle friccion
  ball.x = ball.x + ball.vx *dt
  ball.y = ball.y + ball.vy *dt

  local damping = math.max(0, 1 - ball.friction * dt)
  ball.vx = ball.vx * damping
  ball.vy = ball.vy * damping

  clampToScreen(ball)
end

function love.draw()
  love.graphics.clear(0.16, 0.52, 0.22)

  --lineas de la cancha
  love.graphics.setColor(1, 1, 1, 0.35)
  love.graphics.setLineWidth(3)
  love.graphics.rectangle("line", 24, 24, WIDTH - 48, HEIGHT - 48)
  love.graphics.line(WIDTH * 0.5, 24, WIDTH* 0.5, HEIGHT - 24)
  love.graphics.circle("line", WIDTH * 0.5, HEIGHT * 0.5, CENTER_CIRCLE_RADIUS)
  --bola
  love.graphics.setColor(ball.color)
  love.graphics.circle("fill", ball.x, ball.y, ball.radius)
  -- player
  love.graphics.setColor(player1.color)
  love.graphics.circle("fill", player1.x, player1.y, player1.radius)

  love.graphics.setColor(player2.color)
  love.graphics.circle("fill", player2.x, player2.y, player2.radius)
  -- HUD
  love.graphics.setColor(1, 1, 1)
  love.graphics.printf("P1: WASD | P2: IJKL", 0, 8, WIDTH, "center")
end

function love.keypressed(key)
  if key == "scape" then
    love.event.quit()
  end
end

