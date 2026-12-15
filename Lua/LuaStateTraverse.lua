local ltraverse = require("Util/LuaTraverse/LuaTraverse")
local sformat = string.format
local have_getsize = false

local function getsize()
  return 0
end

if not jit then
  getsize = require("getsize")
  have_getsize = true
end
local _M = {}
local ud_types = {}
do
  local reg = debug.getregistry()
  for k, v in pairs(reg) do
    if "string" == type(k) and type(v) == "table" then
      ud_types[v] = k
    end
  end
end

local function ud_type(ud)
  return ud_types[debug.getmetatable(ud)] or "<unknown>"
end

function _M.dump_stats(file, prev_gc_count)
  local type_cnts = {}
  local type_mem = {}
  local obj_sizes = {}
  local str_data = 0
  
  local function type_inc(t)
    local cnt = type_cnts[t]
    type_cnts[t] = cnt and cnt + 1 or 1
  end
  
  local function type_mem_inc(v)
    if not have_getsize then
      return
    end
    local t = type(v)
    local s = getsize(v)
    local mem = type_mem[t]
    type_mem[t] = mem and mem + s or s
    obj_sizes[#obj_sizes + 1] = {type = t, size = s}
  end
  
  local funcs = {
    edge = function(from, to, how, name)
      type_inc("edges")
    end,
    table = function(v)
      type_inc("table")
      type_mem_inc(v)
    end,
    string = function(v)
      type_inc("string")
      str_data = str_data + #v
      type_mem_inc(v)
    end,
    userdata = function(v)
      type_inc("userdata")
      type_inc(ud_type(v))
      type_mem_inc(v)
    end,
    cdata = function(v)
      type_inc("cdata")
    end,
    func = function(v)
      type_inc("function")
      type_mem_inc(v)
    end,
    thread = function(v)
      type_inc("thread")
      type_mem_inc(v)
    end
  }
  local ignores = {
    type_cnts,
    type_mem,
    funcs,
    obj_sizes
  }
  local n = #ignores + 1
  for k, v in pairs(funcs) do
    ignores[n] = k
    ignores[n + 1] = v
    n = n + 2
  end
  ignores[n] = ignores
  ltraverse.traverse(funcs, ignores)
  local out = {}
  
  local function write_line(fmt, ...)
    out[#out + 1] = sformat(fmt, ...)
  end
  
  local cur_gc_count = collectgarbage("count")
  write_line("GC snapshot: %0.3f MB\n", cur_gc_count / 1024)
  if prev_gc_count then
    write_line("GC delta since last snapshot: %+0.3f MB\n", (cur_gc_count - prev_gc_count) / 1024)
  end
  write_line("str_data = %i bytes\n", str_data)
  write_line("object type counts:\n")
  for t, cnt in pairs(type_cnts) do
    write_line("  %9s = %9i\n", t, cnt)
  end
  write_line("\n")
  if have_getsize then
    write_line("per type memory usage:\n")
    local total = 0
    for t, mem in pairs(type_mem) do
      total = total + mem
      write_line("  %9s = %9i bytes\n", t, mem)
    end
    write_line([[
total: %9i bytes

]], total)
    table.sort(obj_sizes, function(a, b)
      return a.size > b.size
    end)
    write_line("Top object sizes (sorted descending):\n")
    for i, entry in ipairs(obj_sizes) do
      if entry.size > 0 then
        write_line("  %4i: %9s = %9i bytes\n", i, entry.type, entry.size)
      end
      if i >= 50 then
        break
      end
    end
    write_line("\n")
  end
  local fd = file
  local is_str = type(file) == "string"
  if is_str then
    fd = io.open(file, "w")
  end
  fd:write(table.concat(out))
  if is_str then
    fd:close()
  end
  return cur_gc_count
end

return _M
