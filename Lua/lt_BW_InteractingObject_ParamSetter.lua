local lt_BW_InteractingObject_ParamSetter = {}

function lt_BW_InteractingObject_ParamSetter:SetValue(InValue)
  local ParamCount = 0
  if type(InValue) == "number" then
    if InValue == math.floor(InValue) then
      if self.Value_Int ~= InValue then
        self.bValueChanged_Int = true
        ParamCount = 1
      end
      self.Value_Int = InValue
    else
      if self.Value_Float ~= InValue then
        self.bValueChanged_Float = true
        ParamCount = 2
      end
      self.Value_Float = InValue
    end
  elseif type(InValue) == "string" then
    if self.Value_String ~= InValue then
      self.bValueChanged_String = true
      ParamCount = 3
    end
    self.Value_String = InValue
  elseif type(InValue) == "boolean" then
    if self.Value_Bool ~= InValue then
      self.bValueChanged_Bool = true
      ParamCount = 4
    end
    self.Value_Bool = InValue
  elseif type(InValue) == "table" then
    if InValue.x ~= nil and nil ~= InValue.y and nil ~= InValue.z then
      if self.Value_Vector3 ~= InValue then
        self.bValueChanged_Vector3 = true
        ParamCount = 5
      end
      self.Value_Vector3 = InValue
    else
      _SP.Logger.LogError("lt_BW_InteractingObject_ParamSetter:SetValue error , type is %s", type(InValue))
    end
  else
    _SP.Logger.LogError("lt_BW_InteractingObject_ParamSetter:SetValue error , type is %s , but not a number or string or boolean or table", type(InValue))
  end
  self.ParamCount = self.ParamCount or 0
  if ParamCount > self.ParamCount then
    self.ParamCount = ParamCount
  end
  if 0 ~= self.ParamCount then
    self.bValueChanged = true
  end
end

function lt_BW_InteractingObject_ParamSetter:SetStringArrayValue(InValue)
  local ParamCount = 0
  if type(InValue) == "string" then
    if self.Value_StringArray ~= InValue then
      self.bValueChanged_StringArray = true
      ParamCount = 6
    end
    self.Value_StringArray = InValue
  end
  self.ParamCount = self.ParamCount or 0
  if ParamCount > self.ParamCount then
    self.ParamCount = ParamCount
  end
  if 0 ~= self.ParamCount then
    self.bValueChanged = true
  end
end

function lt_BW_InteractingObject_ParamSetter:ApplyValueChange()
  local CallTbl = {}
  local ParamCount = self.ParamCount or 0
  if ParamCount >= 1 then
    CallTbl[#CallTbl + 1] = self.Value_Int
  end
  if ParamCount >= 2 then
    CallTbl[#CallTbl + 1] = self.Value_Float
  end
  if ParamCount >= 3 then
    CallTbl[#CallTbl + 1] = self.Value_String
  end
  if ParamCount >= 4 then
    CallTbl[#CallTbl + 1] = self.Value_Bool
  end
  if ParamCount >= 5 then
    CallTbl[#CallTbl + 1] = self.Value_Vector3
  end
  if ParamCount >= 6 then
    CallTbl[#CallTbl + 1] = self.Value_StringArray
  end
  if 0 == ParamCount then
    return
  end
  UE.UInteractingObjectManager.SetActorParamValue_cpp(self.CurrentWorld, self.ParentInteractingObjectID, table.unpack(CallTbl))
end

function lt_BW_InteractingObject_ParamSetter:ResetValueChange()
  self.bValueChanged = false
  self.bValueChanged_Int = false
  self.bValueChanged_Float = false
  self.bValueChanged_String = false
  self.bValueChanged_Bool = false
  self.bValueChanged_Vector3 = false
  self.bValueChanged_StringArray = false
end

function lt_BW_InteractingObject_ParamSetter:OnCoreTick()
  if self.bValueChanged == true then
    self:ApplyValueChange()
    self:ResetValueChange()
  end
end

function lt_BW_InteractingObject_ParamSetter:OnConstruct(ParentInteractingObjectID)
  self.ParentInteractingObjectID = ParentInteractingObjectID
  self.Value_Int = 0
  self.Value_Float = 0.0
  self.Value_String = ""
  self.Value_Bool = false
  self.Value_Vector3 = _SP.BaseType.FVector.Zero()
  self.Value_StringArray = ""
  self.CurrentWorld = _SP.GetWorld()
end

function lt_BW_InteractingObject_ParamSetter:ResetAllParam()
  self.Value_Int = 0
  self.Value_Float = 0.0
  self.Value_String = ""
  self.Value_Bool = false
  self.Value_Vector3 = _SP.BaseType.FVector.Zero()
  self.Value_StringArray = ""
  self.ParamCount = 5
  self.bValueChanged = true
  self.bValueChanged_Int = true
  self.bValueChanged_Float = true
  self.bValueChanged_String = true
  self.bValueChanged_Bool = true
  self.bValueChanged_Vector3 = true
end

return lt_BW_InteractingObject_ParamSetter
