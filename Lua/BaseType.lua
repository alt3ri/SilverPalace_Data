local BaseType = {}
_SP.BaseType = BaseType
BaseType.FVector4 = require("Global/Common/BaseTypes/LuaVector4")
BaseType.FVector = require("Global/Common/BaseTypes/LuaVector")
BaseType.FVector2D = require("Global/Common/BaseTypes/LuaVector2D")
BaseType.FQuat = require("Global/Common/BaseTypes/LuaQuat")
BaseType.FRotator = require("Global/Common/BaseTypes/LuaRotator")
BaseType.FIntPoint = require("Global/Common/BaseTypes/LuaIntPoint")
BaseType.FIntVector = require("Global/Common/BaseTypes/LuaIntVector")
BaseType.FLinearColor = require("Global/Common/BaseTypes/LuaLinearColor")
BaseType.FColor = require("Global/Common/BaseTypes/LuaColor")
BaseType.TArray = require("Global/Common/LuaArray")
BaseType.AABB2D = require("Global/Common/BaseTypes/LuaAABB2D")
BaseType.AABB3D = require("Global/Common/BaseTypes/LuaAABB3D")
BaseType.FBox = require("Global/Common/BaseTypes/LuaBox")
BaseType.LuaLinkedList = require("Global/Common/LuaLinkedList")
BaseType.LuaQueue = require("Global/Common/LuaQueue")
BaseType.LuaLRUMaker = require("Global/Common/LuaLRU")
BaseType.SimpleObjectPool = require("Global/Common/SimpleObjectPool")
BaseType.ObjectPool = require("Global/Common/LuaObjectPool")
BaseType.DataTableDoubleFormats = {
  FBox = {Format = "<dddddd", Width = 6}
}

function BaseType.IsSpecificBaseType(obj, baseType)
  local objMetatable = getmetatable(obj)
  if not objMetatable then
    return false
  end
  return objMetatable == baseType
end

function BaseType.IsBaseType(obj)
  local baseTypes = {
    BaseType.FVector,
    BaseType.FVector2D,
    BaseType.FVector4,
    BaseType.FQuat,
    BaseType.FIntPoint,
    BaseType.FIntVector,
    BaseType.FLinearColor,
    BaseType.FColor,
    BaseType.FRotator,
    BaseType.AABB2D,
    BaseType.AABB3D,
    BaseType.FBox,
    BaseType.TArray
  }
  local objMetatable = getmetatable(obj)
  if not objMetatable then
    return false
  end
  for _, baseType in ipairs(baseTypes) do
    if objMetatable == baseType then
      return true
    end
  end
  return false
end

function BaseType.testIsBaseType()
  local v = BaseType.FVector:new(1, 2, 3)
  _SP.Logger.Log(BaseType.IsSpecificBaseType(v, BaseType.FVector))
  _SP.Logger.Log(BaseType.IsSpecificBaseType(v, BaseType.FQuat))
  local q = BaseType.FQuat:new(0, 0, 0, 1)
  _SP.Logger.Log(BaseType.IsSpecificBaseType(q, BaseType.FQuat))
  _SP.Logger.Log(BaseType.IsSpecificBaseType(q, BaseType.FVector))
  local p = {x = 1, y = 2}
  _SP.Logger.Log(BaseType.IsSpecificBaseType(p, BaseType.FIntPoint))
  _SP.Logger.Log(BaseType.IsBaseType(v))
  _SP.Logger.Log(BaseType.IsBaseType(q))
  _SP.Logger.Log(BaseType.IsBaseType(p))
end

return BaseType
