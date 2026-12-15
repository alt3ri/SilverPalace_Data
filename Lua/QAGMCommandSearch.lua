local Search = {}
Search.CategoryKey = "__qagm_search__"
Search.TabKey = "__qagm_search_results__"

function Search.NormalizeQuery(value)
  local query = tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
  return query
end

local fields = {
  "DisplayName",
  "Name",
  "EnglishName",
  "DisplayNameEn",
  "Key",
  "Id",
  "ID",
  "CommandId",
  "GmId",
  "ProfileKey",
  "Description"
}

local function SearchText(command)
  local values = {}
  for _, name in ipairs(fields) do
    local value = command[name]
    if type(value) == "string" or type(value) == "number" then
      values[#values + 1] = string.lower(tostring(value))
    end
  end
  return table.concat(values, "\n")
end

local function Matches(text, terms)
  for _, term in ipairs(terms) do
    if not string.find(text, term, 1, true) then
      return false
    end
  end
  return true
end

local IndexCache = setmetatable({}, {__mode = "k"})

local function CatalogRevision(catalog)
  if type(catalog) ~= "table" then
    return nil
  end
  return catalog.RegistryRevision or catalog.Generation or catalog.CatalogGeneration
end

local function BuildIndex(catalog)
  local byKey = catalog and catalog.CommandByKey or {}
  local cached = catalog and IndexCache[catalog]
  if nil ~= cached then
    local revision = CatalogRevision(catalog)
    if nil ~= revision and cached.Revision == revision then
      return cached
    end
    local count = 0
    local valid = true
    for key, command in pairs(byKey) do
      count = count + 1
      if cached.Commands[key] ~= command then
        valid = false
        break
      end
    end
    if valid and count == cached.Count then
      return cached
    end
  end
  local entries, seen = {}, {}
  
  local function Add(command)
    if type(command) ~= "table" then
      return
    end
    local key = command.Key or command.ProfileKey or command.Id
    local identity = key or command
    if seen[identity] then
      return
    end
    seen[identity] = true
    command = byKey[key] or command
    entries[#entries + 1] = {
      Command = command,
      Text = SearchText(command)
    }
  end
  
  for _, category in ipairs(catalog and catalog.Categories or {}) do
    for _, tab in ipairs(category.Tabs or {}) do
      for _, command in ipairs(tab.Commands or {}) do
        Add(command)
      end
    end
  end
  local remaining = {}
  for key in pairs(byKey) do
    remaining[#remaining + 1] = key
  end
  table.sort(remaining, function(left, right)
    return tostring(left) < tostring(right)
  end)
  for _, key in ipairs(remaining) do
    Add(byKey[key])
  end
  local commandSnapshot, count = {}, 0
  for key, command in pairs(byKey) do
    commandSnapshot[key], count = command, count + 1
  end
  cached = {
    Entries = entries,
    Commands = commandSnapshot,
    Map = byKey,
    Count = count,
    Revision = CatalogRevision(catalog)
  }
  if nil ~= catalog then
    IndexCache[catalog] = cached
  end
  return cached
end

function Search.Find(catalog, query)
  local terms = {}
  for term in Search.NormalizeQuery(query):lower():gmatch("%S+") do
    terms[#terms + 1] = term
  end
  if 0 == #terms then
    return {}
  end
  local results = {}
  for _, entry in ipairs(BuildIndex(catalog).Entries) do
    if Matches(entry.Text, terms) then
      results[#results + 1] = entry.Command
    end
  end
  return results
end

function Search.Title(count)
  return "\230\144\156\231\180\162\231\187\147\230\158\156\239\188\136" .. tostring(count or 0) .. "\239\188\137"
end

return Search
