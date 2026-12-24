-- Snake in Lua (terminal)
-- Run: lua snake.lua
-- Controls: w/a/s/d to move, q to quit

local random = math.random
local floor = math.floor
local abs = math.abs

local W, H = 40, 20
local snake = {{x = 10, y = 10}, {x = 9, y = 10}, {x = 8, y = 10}}
local dir = {x = 1, y = 0}
local food = {x = 20, y = 10}
local score = 0
local gameOver = false
local paused = false

function placeFood()
  repeat
    food.x = random(1, W)
    food.y = random(1, H)
  until not collidesWithSnake(food.x, food.y)
end

function collidesWithSnake(x, y)
  for _, s in ipairs(snake) do
    if s.x == x and s.y == y then return true end
  end
  return false
end

function clamp(v, lo, hi)
  return math.max(lo, math.min(hi, v))
end

function update()
  if gameOver or paused then return end

  local head = {x = snake[1].x + dir.x, y = snake[1].y + dir.y}
  head.x = clamp(head.x, 1, W)
  head.y = clamp(head.y, 1, H)

  -- wall collision (die on wall)
  if head.x < 1 or head.x > W or head.y < 1 or head.y > H then
    gameOver = true
    return
  end

  -- self collision
  if collidesWithSnake(head.x, head.y) then
    gameOver = true
    return
  end

  table.insert(snake, 1, head)

  if head.x == food.x and head.y == food.y then
    score = score + 10
    placeFood()
  else
    table.remove(snake)
  end
end

function render()
  io.write("\27[2J\27[H")
  print("=== LUA SNAKE ===")
  print("Score: " .. score .. "  Length: " .. #snake)
  print("Controls: w/a/s/d move, q quit")
  print("")

  local row
  for y = 1, H do
    row = ""
    for x = 1, W do
      local ch = "."
      local col = "\27[0m"
      if x == food.x and y == food.y then
        ch = "*"; col = "\27[32m" -- green
      else
        for i, s in ipairs(snake) do
          if s.x == x and s.y == y then
            ch = i == 1 and "@" or "o"
            col = i == 1 and "\27[36m" or "\27[34m" -- cyan / blue
            break
          end
        end
      end
      row = row .. col .. ch .. "\27[0m"
    end
    print(row)
  end

  if gameOver then
    print("")
    print("\27[31m\27[1mGAME OVER\27[0m")
  end
  io.flush()
end

function main()
  placeFood()
  while true do
    render()
    if gameOver then
      print("Final score: " .. score)
      print("Play again? (y/n): ")
      io.flush()
      local ans = io.read("*l")
      if ans and ans:lower() == "y" then
        snake = {{x = 10, y = 10}, {x = 9, y = 10}, {x = 8, y = 10}}
        dir = {x = 1, y = 0}
        score = 0
        gameOver = false
        placeFood()
      else
        break
      end
    end

    -- non-blocking-ish read; on some terminals this blocks until enter.
    -- For simplicity we read a line and take first char.
    print("Move (w/a/s/d/q): ", end = "")
    io.flush()
    local input = io.read("*l")
    if not input then break end
    local k = input:sub(1,1):lower()
    if k == "q" then break
    elseif k == "w" then dir = {x = 0, y = -1}
    elseif k == "s" then dir = {x = 0, y = 1}
    elseif k == "a" then dir = {x = -1, y = 0}
    elseif k == "d" then dir = {x = 1, y = 0}
    end
    update()
  end
  print("Thanks for playing!")
end

main()
EOF