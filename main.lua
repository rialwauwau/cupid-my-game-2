--disclaimer the coments are in spanish i try to fix some BUGS IF THERE IS ANY TELL ME
--than u for revew my game have a good day
--todos los locals mai men
local WIDTH, HEIGHT = 1200, 650
local MARGIN = 24
local CENTER_R = 90
local GOAL_H = 170
local GOAL_DEPTH = 32
local WIN_SCORE = 5
local POST_R = 6
--el menu y todo eso
local state = "menu"
local score1, score2 = 0, 0
local winner = nil
local lastScorer = nil
local goalTimer = 0

local playBtn = { x = WIDTH * 0.5 - 110, y = HEIGHT * 0.5 + 15, w = 220, h = 52, label = "PLAY"}
local pauseBtn = { x = WIDTH - 235, y = 8, w = 105, h = 28, label = "PAUSE"}
local menuBtn = { x = WIDTH - 122, y = 8, w = 105, h = 28, label = "MENU"}

local posts = {}
--jugadores uwu
local player1 = {
  x = 0,
  y = 0,
  radius =24,
  speed = 260,
  color = {0.91, 0.29, 0.6},
  keys = { left = "a", right = "d", up = "w", down = "s"},
  cooldown = 0,
  shootRange = 46,
  shootPower = 620
}

local player2 = {
  x = 0,
  y = 0,
  radius = 24,
  speed = 260,
  color = { 0.2, 0.72, 0.95 },
  keys = { left = "j", right = "l", up = "i", down = "k" },
  cooldown = 0,
  shootRange = 46,
  shootPower = 620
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
--el poste pa q rebote la pelota
local function makePosts()
  local midY = HEIGHT * 0.5
  local topY = midY - GOAL_H * 0.5
  local botY = midY + GOAL_H * 0.5

  posts = {
    { x = MARGIN, y = topY, r = POST_R },
    { x = MARGIN, y = botY, r = POST_R },
    { x = WIDTH - MARGIN, y = topY, r = POST_R },
    { x = WIDTH - MARGIN, y = botY, r = POST_R }
  }
end
--los jugadores afuera del centro siuuu
local function resetPositions()
  local midX = WIDTH * 0.5
  local midY = HEIGHT * 0.5
  local offset = CENTER_R + player1.radius + 70

  player1.x, player1.y, player1.cooldown = midX - offset, midY - 45, 0
  player2.x, player2.y, player2.cooldown = midX + offset, midY + 45, 0

  ball.x, ball.y = midX, midY
  ball.vx, ball.vy = 0, 0
end
--para restear la partida
local function resetMatch()
  score1, score2 = 0, 0
  winner, lastScorer = nil, nil
  goalTimer = 0
  resetPositions()
end
--suma de goles y todo lo referente a ello
local function onGoal(who)
  lastScorer = who
  if who == 1 then
    score1 = score1 + 1
  else
    score2 = score2 + 1
  end

  if score1 >= WIN_SCORE then
    winner = 1
    state = "gameover"
  elseif score2 >= WIN_SCORE then
    winner = 2
    state = "gameover"
  else
    goalTimer = 1.4
    state = "goal"
  end
end
--la hitbox
local function hitBox(mx, my, box)
  return mx >= box.x and mx <= box.x + box.w and my >= box.y and my <= box.y + box.h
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
    dx = dx * inv
    dy = dy * inv
  end

  p.x = p.x + dx * p.speed * dt
  p.y = p.y + dy * p.speed * dt
  clampToScreen(p)

  if p.cooldown > 0 then
    p.cooldown = math.max(0, p.cooldown - dt)
  end
end
--disparar la bola
local function shootBall(p)
  if p.cooldown > 0 then return end

  local dx, dy = ball.x - p.x, ball.y - p.y
  local dist = math.sqrt(dx * dx + dy * dy)
  if dist > 0 and dist <= p.shootRange + ball.radius then
    ball.vx = (dx / dist) * p.shootPower
    ball.vy = (dy / dist) * p.shootPower
    p.cooldown = 0.35
  end
end
--resuelve choque entre el p1 y la bola
--kickspeed es si > 0, impulsa a bla en la direccion del golpe
--share overlap es true a,nps se separan por igual
local function resolveCircleCollision(a, b, kickSpeed, shareOverLap)
  local dx = b.x - a.x
  local dy = b.y - a.y
  local dist = math.sqrt(dx * dx + dy * dy)
  local minDist = a.radius + b.radius

  if dist < minDist and dist > 0 then
    local nx = dx / dist
    local ny = dy / dist
    local overlap = minDist - dist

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
--funcion para el rebote de los postes

local function bounceOffPosts()
  for _, post in ipairs(posts) do
    local dx, dy = ball.x - post.x, ball.y - post.y
    local dist = math.sqrt(dx * dx + dy * dy)
    local minDist = ball.radius + post.r

    if dist > 0 and dist < minDist then
      local nx, ny = dx / dist, dy / dist
      ball.x = ball.x + nx * (minDist - dist)
      ball.y = ball.y + ny * (minDist - dist)

      local dot = ball.vx * nx + ball.vy * ny
      if dot < 0 then
        ball.vx = (ball.vx - 2 * dot * nx) * 0.85
        ball.vy = (ball.vy - 2 * dot * ny) * 0.85
      end
    end
  end
end
--revision del gol
local function checkGoal()
  local midY = HEIGHT * 0.5
  local inY = ball.y > (midY - GOAL_H * 0.5) and ball.y < (midY + GOAL_H * 0.5)

  if inY and ball.x - ball.radius <= MARGIN then
    onGoal(2)
  elseif inY and ball.x + ball.radius >= WIDTH - MARGIN then
    onGoal(1)
  end
end
--botones menu ig
local function drawButton(btn, highlight)
  love.graphics.setColor(highlight and { 0.12, 0.22, 0.15, 0.92 } or { 0.88, 0.14, 0.1, 0.82})
  love.graphics.rectangle("fill", btn.x, btn.y, btn.w, btn.h, 6, 6)

  love.graphics.setColor(1, 1, 1, 0.85)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", btn.x, btn.y, btn.w, btn.h, 6, 6)

  love.graphics.setColor(1, 1, 1)
  local f = love.graphics.getFont()
  love.graphics.printf(btn.label, btn.x, btn.y + (btn.h - f:getHeight()) * 0.5, btn.w, "center")
end

function love.load()
  love.window.setTitle("Soccer Engine")
  love.window.setMode(WIDTH, HEIGHT)
  makePosts()
  resetMatch()
end

function love.update(dt)
  if state == "goal" then
    goalTimer = goalTimer - dt
    if goalTimer <= 0 then
      resetPositions()
      state = "playing"
    end
    return
  end

  if state ~= "playing" then return end

  movePlayer(player1, dt)
  movePlayer(player2, dt)

  --evite que se superpongan los jugadores
  resolveCircleCollision(player1, player2, 0, true)
  --colisiones de cada jugador con la bola
  local kickPower = 367
  resolveCircleCollision(player1, ball, kickPower, false)
  resolveCircleCollision(player2, ball, kickPower, false)

  -- mover bola y ponerle friccion
  ball.x = ball.x + ball.vx * dt
  ball.y = ball.y + ball.vy * dt

  local damping = math.max(0, 1 - ball.friction * dt)
  ball.vx = ball.vx * damping
  ball.vy = ball.vy * damping

  bounceOffPosts()
  clampToScreen(ball)
  checkGoal()
end

function love.draw()
--el fondo de pasto
  love.graphics.clear(0.16, 0.52, 0.22)
  love.graphics.setColor(0.16, 0.52, 0.22)
  love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)

  local midY = HEIGHT * 0.5
  local goalY = midY - GOAL_H * 0.5

  --canchas
  love.graphics.setColor(1, 1, 1, 0.14)
  love.graphics.rectangle("fill", MARGIN - GOAL_DEPTH, goalY, GOAL_DEPTH, GOAL_H)
  love.graphics.rectangle("fill", WIDTH - MARGIN, goalY, GOAL_DEPTH, GOAL_H)

  love.graphics.setColor(1, 1, 1, 0.8)
  love.graphics.setLineWidth(3)
  love.graphics.rectangle("line", MARGIN - GOAL_DEPTH, goalY, GOAL_DEPTH, GOAL_H)
  love.graphics.rectangle("line", WIDTH - MARGIN, goalY, GOAL_DEPTH, GOAL_H)
  --lineas de la cancha
  love.graphics.setColor(1, 1, 1, 0.35)
  love.graphics.setLineWidth(3)
  love.graphics.rectangle("line", 24, 24, WIDTH - 48, HEIGHT - 48)
  love.graphics.line(WIDTH * 0.5, 24, WIDTH * 0.5, HEIGHT - 24)
  love.graphics.circle("line", WIDTH * 0.5, HEIGHT * 0.5, CENTER_R)
 --palo
  love.graphics.setColor(1, 1, 1)
  for _, post in ipairs(posts) do
    love.graphics.circle("fill", post.x, post.y, post.r)
  end
  --bola
  love.graphics.setColor(ball.color)
  love.graphics.circle("fill", ball.x, ball.y, ball.radius)
  -- player
  love.graphics.setColor(player1.color)
  love.graphics.circle("fill", player1.x, player1.y, player1.radius)

  love.graphics.setColor(player2.color)
  love.graphics.circle("fill", player2.x, player2.y, player2.radius)
 --parte de la puntuacion gol por jugador
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("P1 Goals: " .. score1 .. " (WASD + E)", 14, 10)
  love.graphics.printf("P2 Goals: " .. score2 .. " (IJKL + U)", -250, 10, WIDTH, "right")
  love.graphics.printf(score1 .. "  -  " .. score2, 0, 8, WIDTH, "center")
  love.graphics.printf("First to " .. WIN_SCORE .. " | R: Reset", 0, 26, WIDTH, "center")

  if state == "playing" or state == "paused" or state == "goal" then
    pauseBtn.label = (state == "paused") and "RESUME" or "PAUSE"
    drawButton(pauseBtn, state == "paused")
    drawButton(menuBtn, false)
  end

  if state == "goal" then
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", WIDTH * 0.5 - 200, HEIGHT * 0.5 - 55, 400, 110, 12, 12)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("GOOL", 0, HEIGHT * 0.5 - 32, WIDTH, "center")
    love.graphics.printf("Player " .. tostring(lastScorer) .. " scored!", 0, HEIGHT * 0.5 + 6, WIDTH, "center")
  elseif state == "menu" then
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", WIDTH * 0.5 - 240, HEIGHT * 0.5 - 115, 480, 205, 12, 12)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("SOCCER ENGINE", 0, HEIGHT * 0.5 - 92, WIDTH, "center")
    love.graphics.printf("Player 1: WASD move | E shoot", 0, HEIGHT * 0.5 - 56, WIDTH, "center")
    love.graphics.printf("Player 2: IJKL move | U shoot", 0, HEIGHT * 0.5 - 34, WIDTH, "center")
    drawButton(playBtn, false)
  elseif state == "paused" then
    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", WIDTH * 0.5 - 210, HEIGHT * 0.5 - 65, 420, 130, 10, 10)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("GAME PAUSED", 0, HEIGHT * 0.5 - 38, WIDTH, "center")
    love.graphics.printf("Click RESUME or press P to continue", 0, HEIGHT * 0.5 - 8, WIDTH, "center")
  elseif state == "gameover" then
    love.graphics.setColor(0, 0, 0, 0.65)
    love.graphics.rectangle("fill", WIDTH * 0.5 - 230, HEIGHT * 0.5 - 65, 460, 130, 10, 10)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("PLAYER " .. winner .. " WINS!", 0, HEIGHT * 0.5 - 36, WIDTH, "center")
    love.graphics.printf("R: Play Again | M: Main Menu", 0, HEIGHT * 0.5 + 4, WIDTH, "center")
  end
end

function love.mousepressed(x, y, button)
  if button ~= 1 then return end

  if state == "menu" then
    if hitBox(x, y, playBtn) then
      resetMatch()
      state = "playing"
    end
  elseif state == "playing" or state == "paused" or state == "goal" then
    if hitBox(x, y, pauseBtn) then
      state = (state == "playing") and "paused" or "playing"
    elseif hitBox(x, y, menuBtn) then
      state = "menu"
    end
  end
end

function love.keypressed(key)
  if key == "e" and state == "playing" then
    shootBall(player1)
  elseif key == "u" and state == "playing" then
    shootBall(player2)
  elseif key == "p" then
    if state == "playing" then state = "paused"
    elseif state == "paused" then state = "playing" end
  elseif key == "m" and state ~= "menu" then
    state = "menu"
  elseif key == "return" and state == "menu" then
    resetMatch()
    state = "playing"
  elseif key == "r" and state ~= "menu" then
    resetMatch()
    state = "playing"
  elseif key == "escape" then
    love.event.quit()
  end
end
