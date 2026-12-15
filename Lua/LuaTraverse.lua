local List = {}

function List.new()
  return {first = 0, last = -1}
end

function List.push(list, value)
  local last = list.last + 1
  list.last = last
  list[last] = value
end

function List.pop(list)
  local first = list.first
  if first > list.last then
    error("list is empty")
  end
  local value = list[first]
  list[first] = nil
  list.first = first + 1
  return value
end

function List.isempty(list)
  return list.first > list.last
end

local traverse, edge
local types = {}
local get_metatable, get_environment, get_registry, get_locals, upvalues
if type(debug) == "table" and type(debug.getmetatable) == "function" then
  local get_mt = debug.getmetatable
  
  function get_metatable(val, enabled)
    if enabled then
      return get_mt(val)
    end
  end
elseif type(getmetatable) == "function" then
  function get_metatable(val, enabled)
    if enabled then
      return getmetatable(val)
    end
  end
else
  function get_metatable()
  end
end
if type(debug) == "table" and "function" == type(debug.getfenv) then
  local get_fe = debug.getfenv
  
  function get_environment(val, n, enabled)
    if enabled and 1 == n then
      local uv = get_fe(val)
      return uv, nil ~= uv
    end
    return nil, false
  end
elseif type(debug) == "table" and "function" == type(debug.getuservalue) then
  local get_uv = debug.getuservalue
  if _VERSION < "Lua 5.4" then
    local get_uv_noindex = get_uv
    
    function get_uv(val, n)
      if 1 == n then
        local uv = get_uv_noindex(val)
        return uv, nil ~= uv
      end
      return nil, false
    end
  end
  
  function get_environment(val, n, enabled)
    if enabled then
      local ok, res1, res2 = pcall(get_uv, val, n)
      if ok then
        return res1, res2
      end
      return nil, false
    end
  end
elseif "function" == type(getfenv) then
  function get_environment(val, n, enabled)
    if enabled and 1 == n and type(val) == "function" then
      local uv = getfenv(val)
      
      return uv, nil ~= uv
    end
    return nil, false
  end
else
  function get_environment()
    return nil, false
  end
end
if "table" == type(debug) and type(debug.getregistry) == "function" then
  get_registry = debug.getregistry
else
  function get_registry()
  end
end
if "table" == type(debug) and "function" == type(debug.getinfo) and "function" == type(debug.getlocal) then
  local getinfo, getlocal = debug.getinfo, debug.getlocal
  
  local function getinfo_nothread(_, func, what)
    return getinfo(func, what)
  end
  
  local function getlocal_nothread(_, level, loc)
    return getlocal(level, loc)
  end
  
  function get_locals(thread, enabled)
    if enabled then
      local locs = {}
      local start = 1
      local gi, gl = getinfo, getlocal
      if not thread then
        gi, gl = getinfo_nothread, getlocal_nothread
      end
      local info, i = gi(thread, 0, "nf"), 0
      while info do
        local t = {
          name = info.name,
          func = info.func
        }
        local j, n, v = 1, gl(thread, i, 1)
        while nil ~= n do
          t[j] = {n, v}
          j = j + 1
          n, v = gl(thread, i, j)
        end
        i = i + 1
        locs[i] = t
        if info.func == traverse then
          start = i + 1
        end
        info = gi(thread, i, "nf")
      end
      return locs, start
    end
  end
else
  function get_locals()
  end
end

local function dummy_iter()
end

if "table" == type(debug) and "function" == type(debug.getupvalue) then
  local get_up, uv_iter = debug.getupvalue
  if _VERSION == "Lua 5.1" then
    function uv_iter(state)
      local name, uv = get_up(state.value, state.n)
      
      state.n = state.n + 1
      return name, uv, nil
    end
  else
    local get_upid
    if "function" == type(debug.upvalueid) then
      get_upid = debug.upvalueid
    end
    
    function uv_iter(state)
      local name, uv = get_up(state.value, state.n)
      state.n = state.n + 1
      if "_ENV" == name and not state.show_env then
        return uv_iter(state)
      end
      local id
      if nil ~= get_upid and nil ~= name then
        id = get_upid(state.value, state.n - 1)
      end
      return name, uv, id
    end
  end
  
  function upvalues(val, enabled, show_env)
    if enabled then
      return uv_iter, {
        value = val,
        n = 1,
        show_env = show_env
      }
    else
      return dummy_iter
    end
  end
else
  function upvalues()
    return dummy_iter
  end
end

local function handle_metatable(env, obj)
  local mtable = get_metatable(obj)
  if nil ~= mtable then
    edge(env, obj, mtable, "ismetatable", nil)
  end
end

local function handle_environment(env, obj)
  local n = 0
  repeat
    n = n + 1
    local fenv, has_env = get_environment(obj, n)
    if has_env and nil ~= fenv then
      edge(env, obj, fenv, "environment", nil)
    end
  until not has_env
end

local function handle_locals(env, obj)
  local stack = get_locals(obj)
  if not stack then
    return
  end
  for _, frame in ipairs(stack) do
    for local_entry in ipairs(frame) do
      local local_name, local_value = local_entry[1], local_entry[2]
      edge(env, obj, local_name, "isname", nil)
      edge(env, obj, local_value, "local", local_name)
    end
  end
end

function traverse(funcs, ignoreobjs, seenobjs)
  local env = {
    marked = seenobjs or {},
    list = List.new(),
    funcs = funcs
  }
  if ignoreobjs then
    for i = 1, #ignoreobjs do
      env.marked[ignoreobjs[i]] = true
    end
  end
  env.marked.traverse = true
  env.marked[traverse] = true
  edge(env, nil, "_G", "isname", nil)
  edge(env, nil, _G, "value", "_G")
  local registry = get_registry()
  if nil ~= registry then
    edge(env, nil, registry, "value", "REGISTRY")
  end
  handle_locals(env, nil)
  while not List.isempty(env.list) do
    local obj = List.pop(env.list)
    local t = type(obj)
    types[t](env, obj)
  end
end

function types.table(env, obj)
  local f = env.funcs.table
  if f then
    f(obj)
  end
  for key, value in pairs(obj) do
    edge(env, obj, key, "key", nil)
    edge(env, obj, value, "value", key)
  end
  handle_metatable(env, obj)
end

function types.string(env, obj)
  local f = env.funcs.string
  if f then
    f(obj)
  end
end

function types.userdata(env, obj)
  local f = env.funcs.userdata
  if f then
    f(obj)
  end
  handle_metatable(env, obj)
  handle_environment(env, obj)
end

types["function"] = function(env, obj)
  local f = env.funcs.func
  if f then
    f(obj)
  end
  handle_environment(env, obj)
  for name, value in upvalues(obj, true, true) do
    edge(env, obj, name, "isname", nil)
    edge(env, obj, value, "upvalue", name)
  end
end

function types.thread(env, t)
  local f = env.funcs.thread
  if f then
    f(t)
  end
  handle_environment(env, t)
  handle_locals(env, t)
end

function edge(env, from, to, how, name)
  local t = type(to)
  if to and "boolean" ~= t and "number" ~= t and "new" ~= t then
    if not env.marked[to] then
      env.marked[to] = true
      List.push(env.list, to)
    end
    local f = env.funcs.edge
    if f then
      f(from, to, how, name)
    end
  end
end

return {traverse = traverse}
