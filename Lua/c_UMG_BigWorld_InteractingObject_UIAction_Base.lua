local c_UMG_BigWorld_InteractingObject_UIAction_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigWorld_InteractingObject_UIAction_Base:New(o)
  o = o or {}
  self.__index = self
  o.super = self
  setmetatable(o, self)
  return o
end

function c_UMG_BigWorld_InteractingObject_UIAction_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigWorld_InteractingObject_UIAction_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigWorld_InteractingObject_UIAction_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigWorld_InteractingObject_UIAction_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigWorld_InteractingObject_UIAction_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigWorld_InteractingObject_UIAction_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigWorld_InteractingObject_UIAction_Base:Button_PickUp_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_BigWorld_InteractingObject_UIAction_Base:Button_PickUp_OnButtonClicked Please override this function on Controller")
end

return c_UMG_BigWorld_InteractingObject_UIAction_Base
