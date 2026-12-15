local M = {}
M.DefaultHorizontalFirst = true
local ROUTE_EPS = 0.5
M.SEG_EPS = 0.25

local function classifyEndpoints(ax, ay, bx, by)
  local sameX = math.abs(ax - bx) < ROUTE_EPS
  local sameY = math.abs(ay - by) < ROUTE_EPS
  return sameX, sameY
end

function M.RouteOrthogonalXY(ax, ay, bx, by, horizontalFirst)
  local hf = horizontalFirst
  if nil == hf then
    hf = M.DefaultHorizontalFirst
  end
  local sameX, sameY = classifyEndpoints(ax, ay, bx, by)
  if sameX or sameY then
    return {
      {x = ax, y = ay},
      {x = bx, y = by}
    }, 1
  end
  if hf then
    return {
      {x = ax, y = ay},
      {x = bx, y = ay},
      {x = bx, y = by}
    }, 2
  end
  return {
    {x = ax, y = ay},
    {x = ax, y = by},
    {x = bx, y = by}
  }, 2
end

local function appendPoint(pts, x, y, eps)
  if 0 == #pts then
    pts[#pts + 1] = {x = x, y = y}
    return
  end
  local p = pts[#pts]
  if eps <= math.abs(p.x - x) or eps <= math.abs(p.y - y) then
    pts[#pts + 1] = {x = x, y = y}
  end
end

function M.RouteFanInToSameEnd(sx, sy, ex, ey, yTrunk)
  local eps = ROUTE_EPS
  local pts = {}
  appendPoint(pts, sx, sy, eps)
  if eps <= math.abs(sy - yTrunk) then
    appendPoint(pts, sx, yTrunk, eps)
  end
  if eps <= math.abs(sx - ex) then
    appendPoint(pts, ex, yTrunk, eps)
  end
  if eps <= math.abs(yTrunk - ey) then
    appendPoint(pts, ex, ey, eps)
  end
  local n = #pts
  if n < 2 then
    return pts, 0
  end
  return pts, n - 1
end

local function xBucketKey(x)
  local eps = M.SEG_EPS
  return math.floor((x + eps * 0.5) / eps)
end

local function yBucketKey(y)
  local eps = M.SEG_EPS
  return math.floor((y + eps * 0.5) / eps)
end

local function isHorizontalSeg(ax, ay, bx, by)
  local eps = M.SEG_EPS
  return eps > math.abs(ay - by) and eps <= math.abs(ax - bx)
end

local function isVerticalSeg(ax, ay, bx, by)
  local eps = M.SEG_EPS
  return eps > math.abs(ax - bx) and eps <= math.abs(ay - by)
end

function M.AppendSegmentsFromPolyline(points, horizontalOut, verticalOut)
  if not points or #points < 2 then
    return
  end
  local eps = M.SEG_EPS
  for i = 1, #points - 1 do
    local p0, p1 = points[i], points[i + 1]
    if not (p0 and p1) then
      break
    end
    local ax, ay, bx, by = p0.x, p0.y, p1.x, p1.y
    if eps >= math.abs(ax - bx) + math.abs(ay - by) then
    elseif isHorizontalSeg(ax, ay, bx, by) then
      local xlo, xhi = ax, bx
      if xlo > xhi then
        xlo, xhi = xhi, xlo
      end
      local y = (ay + by) * 0.5
      horizontalOut[#horizontalOut + 1] = {
        y = y,
        xlo = xlo,
        xhi = xhi
      }
    elseif isVerticalSeg(ax, ay, bx, by) then
      local ylo, yhi = ay, by
      if ylo > yhi then
        ylo, yhi = yhi, ylo
      end
      local x = (ax + bx) * 0.5
      verticalOut[#verticalOut + 1] = {
        x = x,
        ylo = ylo,
        yhi = yhi
      }
    else
      _SP.Logger.LogWarn(string.format("[CBN_OrthogonalRouter] \233\157\158\232\189\180\229\175\185\233\189\144\230\174\181\239\188\140\232\183\179\232\191\135: (%.2f,%.2f)-(%.2f,%.2f)", ax, ay, bx, by))
    end
  end
end

function M.MergeHorizontalSegments(horizontal)
  local eps = M.SEG_EPS
  local byKey = {}
  for _, s in ipairs(horizontal) do
    local k = yBucketKey(s.y)
    if not byKey[k] then
      byKey[k] = {}
    end
    local t = byKey[k]
    t[#t + 1] = {
      y = s.y,
      xlo = s.xlo,
      xhi = s.xhi
    }
  end
  local merged = {}
  for _, list in pairs(byKey) do
    if #list > 0 then
      table.sort(list, function(a, b)
        if a.xlo ~= b.xlo then
          return a.xlo < b.xlo
        end
        return a.xhi < b.xhi
      end)
      local yRef = list[1].y
      local a, b = list[1].xlo, list[1].xhi
      for i = 2, #list do
        local it = list[i]
        if it.xlo <= b + eps then
          b = math.max(b, it.xhi)
        else
          merged[#merged + 1] = {
            y = yRef,
            xlo = a,
            xhi = b
          }
          a, b = it.xlo, it.xhi
        end
      end
      merged[#merged + 1] = {
        y = yRef,
        xlo = a,
        xhi = b
      }
    end
  end
  return merged
end

function M.MergeVerticalSegments(vertical)
  local eps = M.SEG_EPS
  local byKey = {}
  for _, s in ipairs(vertical) do
    local k = xBucketKey(s.x)
    if not byKey[k] then
      byKey[k] = {}
    end
    local t = byKey[k]
    t[#t + 1] = {
      x = s.x,
      ylo = s.ylo,
      yhi = s.yhi
    }
  end
  local merged = {}
  for _, list in pairs(byKey) do
    if #list > 0 then
      table.sort(list, function(a, b)
        if a.ylo ~= b.ylo then
          return a.ylo < b.ylo
        end
        return a.yhi < b.yhi
      end)
      local xRef = list[1].x
      local a, b = list[1].ylo, list[1].yhi
      for i = 2, #list do
        local it = list[i]
        if it.ylo <= b + eps then
          b = math.max(b, it.yhi)
        else
          merged[#merged + 1] = {
            x = xRef,
            ylo = a,
            yhi = b
          }
          a, b = it.ylo, it.yhi
        end
      end
      merged[#merged + 1] = {
        x = xRef,
        ylo = a,
        yhi = b
      }
    end
  end
  return merged
end

return M
