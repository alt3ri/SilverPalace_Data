local TypeConversion = {}
local BaseType = require("Global/Common/BaseType")

function TypeConversion.toUEVector4(luaVector)
  return UE.FVector4(luaVector.x, luaVector.y, luaVector.z, luaVector.w)
end

function TypeConversion.toUELinearColorFromVector4(luaVector)
  return UE.FLinearColor(luaVector.x, luaVector.y, luaVector.z, luaVector.w)
end

function TypeConversion.toLuaVector4(ueVector)
  return BaseType.FVector4:new(ueVector.X, ueVector.Y, ueVector.Z, ueVector.W)
end

function TypeConversion.toUEVector(luaVector)
  return UE.FVector(luaVector.x, luaVector.y, luaVector.z)
end

function TypeConversion.toLuaVector(ueVector)
  return BaseType.FVector:new(ueVector.X, ueVector.Y, ueVector.Z)
end

function TypeConversion.toUEVector2D(luaVector)
  return UE.FVector2D(luaVector.x, luaVector.y)
end

function TypeConversion.toLuaVector2D(ueVector)
  return BaseType.FVector2D:new(ueVector.X, ueVector.Y)
end

function TypeConversion.toUEQuat(luaQuat)
  return UE.FQuat(luaQuat.x, luaQuat.y, luaQuat.z, luaQuat.w)
end

function TypeConversion.toLuaQuat(ueQuat)
  return BaseType.FQuat:new(ueQuat.X, ueQuat.Y, ueQuat.Z, ueQuat.W)
end

function TypeConversion.toUERotator(luaRotator)
  return UE.FRotator(luaRotator.pitch, luaRotator.yaw, luaRotator.roll)
end

function TypeConversion.toLuaRotator(ueRotator)
  return BaseType.FRotator:new(ueRotator.Pitch, ueRotator.Yaw, ueRotator.Roll)
end

function TypeConversion.toUEIntPoint(luaIntPoint)
  return UE.FIntPoint(luaIntPoint.x, luaIntPoint.y)
end

function TypeConversion.toLuaIntPoint(ueIntPoint)
  return BaseType.FIntPoint:new(ueIntPoint.X, ueIntPoint.Y)
end

function TypeConversion.toUEIntVector(luaIntVector)
  return UE.FIntVector(luaIntVector.x, luaIntVector.y, luaIntVector.z)
end

function TypeConversion.toLuaIntVector(ueIntVector)
  return BaseType.FIntVector:new(ueIntVector.X, ueIntVector.Y, ueIntVector.Z)
end

function TypeConversion.toUELinearColor(luaColor)
  return UE.FLinearColor(luaColor.r, luaColor.g, luaColor.b, luaColor.a)
end

function TypeConversion.toUESlateColor(luaColor)
  local LinearColor = UE.FLinearColor(luaColor.r, luaColor.g, luaColor.b, luaColor.a)
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = LinearColor
  return SlateColor
end

function TypeConversion.toLuaLinearColor(ueColor)
  return BaseType.FLinearColor:new(ueColor.R, ueColor.G, ueColor.B, ueColor.A)
end

function TypeConversion.toUEColor(luaColor)
  return UE.FColor(luaColor.r, luaColor.g, luaColor.b, luaColor.a)
end

function TypeConversion.toLuaColor(ueColor)
  return BaseType.FColor:new(ueColor.R, ueColor.G, ueColor.B, ueColor.A)
end

TypeConversion.CppBaseType = {
  int = 1,
  bool = 2,
  float = 3,
  string = 4,
  vec2 = 5
}

function TypeConversion.toUETArray(luaArray, elementType)
  local ueArray
  if nil == elementType or elementType == TypeConversion.CppBaseType.int then
    ueArray = UE.TArray(0)
    luaArray:ForEach(function(_, item)
      ueArray:Add(item)
    end)
  elseif elementType == TypeConversion.CppBaseType.float then
    ueArray = UE.TArray(0.0)
    luaArray:ForEach(function(_, item)
      ueArray:Add(item)
    end)
  elseif elementType == TypeConversion.CppBaseType.string then
    ueArray = UE.TArray("")
    luaArray:ForEach(function(_, item)
      ueArray:Add(item)
    end)
  elseif elementType == TypeConversion.CppBaseType.bool then
    ueArray = UE.TArray(false)
    luaArray:ForEach(function(_, item)
      ueArray:Add(item)
    end)
  elseif elementType == TypeConversion.CppBaseType.vec2 then
    ueArray = UE.TArray(UE.FVector2D(0, 0))
    luaArray:ForEach(function(_, item)
      ueArray:Add(_SP.TypeConversion.toUEVector2D(item))
    end)
  end
  return ueArray
end

function TypeConversion.toLuaTArray(ueArray)
  local luaArray = BaseType.TArray.New()
  for i = 1, ueArray:Length() do
    luaArray:Add(ueArray:Get(i))
  end
  return luaArray
end

function TypeConversion.NewTransform(pos, rotator)
  return UE.FTransform(_SP.TypeConversion.toUEQuat(BaseType.FQuat.FromRotator(rotator)), _SP.TypeConversion.toUEVector(pos))
end

function TypeConversion.NewTransformX(Location, Rotator)
  return UE.FTransform(Rotator:ToQuat(), Location)
end

function TypeConversion.NewProtoVector3Int(x, y, z)
  return {
    x = math.floor(x),
    y = math.floor(y),
    z = math.floor(z)
  }
end

return TypeConversion
