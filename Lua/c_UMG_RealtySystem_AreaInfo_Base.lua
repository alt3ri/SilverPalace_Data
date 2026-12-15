local c_UMG_RealtySystem_AreaInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_AreaInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Temp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_AreaInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_AreaInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_AreaInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_AreaInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_AreaInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_AreaInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_AreaInfo_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_AreaInfo_Base:BindEvent_Btn_Temp_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_AreaInfo_Base:BindEvent_Btn_Temp_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_AreaInfo_Base:BindEvent_Btn_Temp_OnPressed()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_AreaInfo_Base:BindEvent_Btn_Temp_OnPressed Please override this function on Controller")
end

function c_UMG_RealtySystem_AreaInfo_Base:BindEvent_Btn_Temp_OnReleased()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_AreaInfo_Base:BindEvent_Btn_Temp_OnReleased Please override this function on Controller")
end

function c_UMG_RealtySystem_AreaInfo_Base:BindEvent_Btn_Temp_OnHovered()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_AreaInfo_Base:BindEvent_Btn_Temp_OnHovered Please override this function on Controller")
end

function c_UMG_RealtySystem_AreaInfo_Base:BindEvent_Btn_Temp_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_AreaInfo_Base:BindEvent_Btn_Temp_OnUnhovered Please override this function on Controller")
end

return c_UMG_RealtySystem_AreaInfo_Base
