_SPEditor = {}
print("StartUp In Editor")
_SP.StartTime = 0

function _SPEditor.StartInEngine(ModuleTypeID)
  print("StartInEngine ")
  if _SP.StartTime < 1 then
    local GameModuleType = _SP.CPPUtil.GetModuleTypeOnGameInitialize()
    if nil ~= ModuleTypeID then
      GameModuleType = ModuleTypeID
    end
    _SP.StartTime = _SP.StartTime + 1
    if GameModuleType == _SP.CommonDefine.ModuleType.Splash then
      print("StartUp In Editor , ModuleType : Splash")
      return
    else
    end
    if nil ~= _SP.UIManager then
      _SP.UIManager:CreateCommonUI()
    else
      _SP.Logger.LogError("StartInEngine UIManager is nil")
    end
    print("StartUp In Editor , ModuleType : " .. tostring(GameModuleType))
    if nil ~= _SP.SceneManager then
      _SP.MultiLanguageManager:SetLanguageType(_SP.MultiLanguageManager.Config.LanguageType.c_zh)
      _SP.SceneManager:StartInEditor(UE.USPGameLuaFunctionLibrary.GetCurrentLevelName(_SP.GetWorld()), GameModuleType)
    else
      _SP.Logger.LogError("StartInEngine SceneManager is nil")
    end
  end
end

function _SPEditor.PrintAllTable(maxdeep)
  local spaceAdd = 4
  local _maxdeep = maxdeep or 15
  local currentdeep = 1
  
  local function getTableStr(t, name, space, deep)
    local str = string.format("%s%s = {\n", string.rep(" ", space - spaceAdd), name or "table")
    local init = false
    deep = deep + 1
    if deep > _maxdeep then
      return ""
    end
    for k, v in pairs(t) do
      if "table" == type(v) then
        str = str .. getTableStr(v, k, space + spaceAdd, deep)
      else
        if "string" == type(v) and string.len(v) > 2 and string.sub(v, 1, 3) == "cs." then
          init = true
        end
        str = str .. string.format("%s%s = %s\n", string.rep(" ", space), k, v)
      end
    end
    str = str .. string.rep(" ", space - spaceAdd) .. "}\n"
    return str
  end
  
  if type(_G) == "table" then
    print("\n" .. getTableStr(_G, "_G", spaceAdd, currentdeep))
  else
    print("error")
  end
end
