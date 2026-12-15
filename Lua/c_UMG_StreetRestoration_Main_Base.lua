local c_UMG_StreetRestoration_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StreetRestoration_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Dynamic_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_StreetRestoration_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_StreetRestoration_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_StreetRestoration_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_StreetRestoration_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_StreetRestoration_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_StreetRestoration_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_StreetRestoration_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_StreetRestoration_Main_Base:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_StreetRestoration_Main_Base:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_StreetRestoration_Main_Base
