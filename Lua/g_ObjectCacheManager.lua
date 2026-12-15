local ObjectCacheManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function ObjectCacheManager:OnInitialize()
  _SP.ObjectCacheManager = self
  self.profileName = "g_ObjectCacheManager"
  self.ScaleLevelChangedId = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnScaleLevelChanged)
end

function ObjectCacheManager:OnUnInitialize()
  if self.OnScaleLevelChangedBindID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.ScaleLevelChangedId)
    self.ScaleLevelChangedId = nil
  end
  if not _SP.IsShipping then
    self:PrintPoolDebugInfo()
  end
end

local VectorPoolConfig = {
  {
    _PrecacheSize = 0,
    _MinPoolSize = 0,
    _MaxPoolSize = 0
  },
  {
    _PrecacheSize = 2000,
    _MinPoolSize = 0,
    _MaxPoolSize = 20000
  },
  {
    _PrecacheSize = 4000,
    _MinPoolSize = 0,
    _MaxPoolSize = 20000
  }
}
local Vector2DPoolConfig = {
  {
    _PrecacheSize = 0,
    _MinPoolSize = 0,
    _MaxPoolSize = 0
  },
  {
    _PrecacheSize = 50,
    _MinPoolSize = 0,
    _MaxPoolSize = 500
  },
  {
    _PrecacheSize = 100,
    _MinPoolSize = 0,
    _MaxPoolSize = 1000
  }
}
local RotatorPoolConfig = {
  {
    _PrecacheSize = 0,
    _MinPoolSize = 0,
    _MaxPoolSize = 0
  },
  {
    _PrecacheSize = 600,
    _MinPoolSize = 0,
    _MaxPoolSize = 6000
  },
  {
    _PrecacheSize = 1200,
    _MinPoolSize = 0,
    _MaxPoolSize = 2000
  }
}
local QuatPoolConfig = {
  {
    _PrecacheSize = 0,
    _MinPoolSize = 0,
    _MaxPoolSize = 0
  },
  {
    _PrecacheSize = 150,
    _MinPoolSize = 0,
    _MaxPoolSize = 1500
  },
  {
    _PrecacheSize = 300,
    _MinPoolSize = 0,
    _MaxPoolSize = 3000
  }
}
local IntPointPoolConfig = {
  {
    _PrecacheSize = 0,
    _MinPoolSize = 0,
    _MaxPoolSize = 0
  },
  {
    _PrecacheSize = 30,
    _MinPoolSize = 0,
    _MaxPoolSize = 300
  },
  {
    _PrecacheSize = 60,
    _MinPoolSize = 0,
    _MaxPoolSize = 600
  }
}

local function InitObjectPool(BaseType)
  for i = 1, BaseType.ObjectPool._PrecacheSize do
    table.insert(BaseType.ObjectPool._Free, BaseType:_NewObject())
  end
  BaseType.ObjectPool._ActiveCount = BaseType.ObjectPool._ActiveCount + BaseType.ObjectPool._PrecacheSize
  BaseType.ObjectPool._TotalCreateCount = BaseType.ObjectPool._TotalCreateCount + BaseType.ObjectPool._PrecacheSize
  BaseType.ObjectPool._Init = true
end

local function SetPoolConfig(BaseType, PoolConfig, ScaleLevel)
  local Level = ScaleLevel > 3 and 3 or ScaleLevel > 1 and 2 or 1
  local LevelConfig = PoolConfig[Level]
  BaseType.ObjectPool._PrecacheSize = LevelConfig._PrecacheSize
  BaseType.ObjectPool._MinPoolSize = LevelConfig._MinPoolSize
  BaseType.ObjectPool._MaxPoolSize = LevelConfig._MaxPoolSize
  if not BaseType.ObjectPool._Init then
    InitObjectPool(BaseType)
  end
end

function ObjectCacheManager:_GC(BaseType, Object)
  local FreeCount = #BaseType.ObjectPool._Free
  local NeedAddToPool = type(getmetatable(Object)) == "table" and BaseType.ObjectPool._Init and FreeCount < BaseType.ObjectPool._MaxPoolSize and (FreeCount < BaseType.ObjectPool._ActiveCount / 2 or FreeCount < BaseType.ObjectPool._MinPoolSize)
  if NeedAddToPool then
    table.insert(BaseType.ObjectPool._Free, Object)
    setmetatable(Object, BaseType)
  else
    BaseType.ObjectPool._ActiveCount = BaseType.ObjectPool._ActiveCount - 1
  end
end

function ObjectCacheManager:_NewObject(BaseType)
  local obj
  local ObjectPool = BaseType.ObjectPool
  if #ObjectPool._Free > 0 then
    obj = table.remove(ObjectPool._Free)
    obj:ResetObject()
    ObjectPool._ReuseCount = ObjectPool._ReuseCount + 1
  else
    obj = BaseType:_NewObject()
    ObjectPool._ActiveCount = ObjectPool._ActiveCount + 1
    ObjectPool._TotalCreateCount = ObjectPool._TotalCreateCount + 1
  end
  return obj
end

function ObjectCacheManager:OnScaleLevelChanged(ScaleLevel)
  SetPoolConfig(_SP.BaseType.FVector, VectorPoolConfig, ScaleLevel)
  SetPoolConfig(_SP.BaseType.FVector2D, Vector2DPoolConfig, ScaleLevel)
  SetPoolConfig(_SP.BaseType.FRotator, RotatorPoolConfig, ScaleLevel)
  SetPoolConfig(_SP.BaseType.FQuat, QuatPoolConfig, ScaleLevel)
  SetPoolConfig(_SP.BaseType.FIntPoint, IntPointPoolConfig, ScaleLevel)
end

function ObjectCacheManager:PrintPoolDebugInfo()
  local BaseObjects = {
    "FVector",
    "FVector2D",
    "FRotator",
    "FQuat",
    "FIntPoint"
  }
  local LogInfo = [[

Lua base type pool debug information:
]]
  for _, ObjectName in ipairs(BaseObjects) do
    local ObjectPool = _SP.BaseType[ObjectName].ObjectPool
    local Line = string.format("%s: ActiveCount [%d], TotalCreateCount [%d], ReuseCount [%d]\n", ObjectName, ObjectPool._ActiveCount, ObjectPool._TotalCreateCount, ObjectPool._ReuseCount)
    LogInfo = LogInfo .. Line
  end
  _SP.Logger.Log(LogInfo)
end

return ObjectCacheManager
