local s_CSM_M_TagSignCache = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MapCache, TagTypeCache, TagSignCache

function s_CSM_M_TagSignCache:OnConstruct()
  self.SignCounter = 5001
  self.SignCache = {}
  self.TablePool = _SP.BaseType.SimpleObjectPool:new({})
  self.TablePool:Prepare(40)
end

function s_CSM_M_TagSignCache:OnInitialize()
end

function s_CSM_M_TagSignCache:OnUnInitialize()
end

function s_CSM_M_TagSignCache:QueryTagSign(MapID, TagType, TagID)
  MapCache = self.SignCache[MapID]
  if not MapCache then
    return nil
  end
  TagTypeCache = MapCache[TagType]
  if not TagTypeCache then
    return nil
  end
  return TagTypeCache[TagID]
end

function s_CSM_M_TagSignCache:GetTagSign(MapID, TagType, TagID)
  MapCache = self.SignCache[MapID]
  if not MapCache then
    MapCache = self.TablePool:PopObject()
    self.SignCache[MapID] = MapCache
  end
  TagTypeCache = MapCache[TagType]
  if not TagTypeCache then
    TagTypeCache = self.TablePool:PopObject()
    MapCache[TagType] = TagTypeCache
  end
  TagSignCache = TagTypeCache[TagID]
  if not TagSignCache then
    TagSignCache = self.SignCounter
    TagTypeCache[TagID] = TagSignCache
    self.SignCounter = self.SignCounter + 1
  end
  return TagSignCache
end

return s_CSM_M_TagSignCache
