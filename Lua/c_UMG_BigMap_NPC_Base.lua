local c_UMG_BigMap_NPC_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_NPC_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_NPC_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_NPC_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_NPC_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_NPC_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_NPC_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_NPC_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_NPC_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMap_NPC_Base:Btn_Delivery_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_NPC_Base:Btn_Delivery_OnButtonClicked Please override this function on Controller")
end

return c_UMG_BigMap_NPC_Base
