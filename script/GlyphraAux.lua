--Shared rules for Glyphra cards. This does not alter Manifest or Ambush.
Glyphra=Glyphra or {}
Glyphra.SET=0x9618
Glyphra.TOKEN=951004025
Glyphra.ANIMUS=951004029
Glyphra.SPELL_ARROWS={[951004001]=true,[951004002]=true,[951004003]=true,[951004004]=true,
	[951004021]=true,[951004022]=true,[951004023]=true,[951004024]=true}
Glyphra.WIN_REASON=0x60
Glyphra.PRECURSORS={951004001,951004002,951004003,951004004,951004005,951004006,951004007,
	951004008,951004009,951004010,951004021,951004022,951004023,951004024}
Glyphra.ARROW_PAIRS={
	LINK_MARKER_TOP|LINK_MARKER_BOTTOM,
	LINK_MARKER_LEFT|LINK_MARKER_RIGHT,
	LINK_MARKER_TOP_LEFT|LINK_MARKER_BOTTOM_RIGHT,
	LINK_MARKER_TOP_RIGHT|LINK_MARKER_BOTTOM_LEFT
}

function Glyphra.IsMonsterCard(c)
	return c:IsSetCard(Glyphra.SET) and c:IsOriginalType(TYPE_MONSTER)
end
function Glyphra.IsLinkCard(c)
	return c:IsSetCard(Glyphra.SET) and c:IsOriginalType(TYPE_LINK)
end
function Glyphra.IsLinkMonster(c)
	return c:IsFaceup() and c:IsSetCard(Glyphra.SET) and c:IsLinkMonster()
end
function Glyphra.IsArrowTarget(c)
	return c:IsFaceup() and Glyphra.IsLinkCard(c) and c:IsLocation(LOCATION_MZONE|LOCATION_SZONE)
end
function Glyphra.CanPlace(c)
	return Glyphra.IsMonsterCard(c) and not c:IsForbidden()
end
function Glyphra.CanPlaceLink(c)
	return Glyphra.IsLinkCard(c) and not c:IsForbidden()
end
function Glyphra.PlaceAsSpell(c,e,tp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or not Glyphra.CanPlace(c) then return false end
	if not Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then return false end
	local te=Effect.CreateEffect(e:GetHandler())
	te:SetType(EFFECT_TYPE_SINGLE)
	te:SetCode(EFFECT_CHANGE_TYPE)
	te:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	if Glyphra.SPELL_ARROWS[c:GetOriginalCode()] then
		te:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CLIENT_HINT)
		te:SetDescription(aux.Stringid(c:GetOriginalCode(),2))
	end
	te:SetValue(TYPE_SPELL|TYPE_CONTINUOUS|(Glyphra.SPELL_ARROWS[c:GetOriginalCode()] and TYPE_LINK or 0))
	te:SetReset(RESET_EVENT|RESETS_STANDARD-RESET_TURN_SET)
	c:RegisterEffect(te)
	local material=Effect.CreateEffect(e:GetHandler())
	material:SetType(EFFECT_TYPE_SINGLE)
	material:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	material:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_SINGLE_RANGE)
	material:SetRange(LOCATION_SZONE)
	material:SetValue(function(e,lc)
		return not Glyphra.IsAnimusMaterial(e:GetHandler(),lc)
	end)
	material:SetReset(RESET_EVENT|RESETS_STANDARD-RESET_TURN_SET)
	c:RegisterEffect(material)
	return true
end

--Use the current material arrows (including Cartographer/Compass), but the
--destination's printed arrows. The ordinary Link Rating sum still applies.
function Glyphra.IsAnimusMaterial(c,lc)
	return lc and lc:IsSetCard(Glyphra.SET) and lc:IsLinkMonster() and lc:GetLink()==2
		and c:IsLocation(LOCATION_SZONE) and c:IsFaceup() and Glyphra.IsLinkCard(c) and c:Level()==1
		and Duel.GetFlagEffect(c:GetControler(),Glyphra.ANIMUS)>0
end
function Glyphra.MatchingArrows(g,lc)
	local arrows=0
	for tc in g:Iter() do
		if tc:IsLinkMonster() or Glyphra.IsAnimusMaterial(tc,lc) then arrows=arrows|tc:GetLinkMarker() end
	end
	return arrows&lc:LinkMarker()==lc:LinkMarker()
end
function Glyphra.LinkMaterial(c,lc,sumtype,tp)
	if not c:IsSetCard(Glyphra.SET,lc,sumtype,tp) then return false end
	if lc:GetLink()==1 then return not c:IsType(TYPE_LINK,lc,sumtype,tp) end
	return c:IsType(TYPE_LINK,lc,sumtype,tp)
end
function Glyphra.AddLinkProcedure(c,min,specialchk)
	c:EnableReviveLimit()
	Link.AddProcedure(c,Glyphra.LinkMaterial,min,c:GetLink(),
		specialchk or (min>1 and Glyphra.MatchingArrows or nil))
	Glyphra.AddIllusionBattleEffects(c)
	aux.GlobalCheck(Glyphra,function()
		local ge=Effect.GlobalEffect()
		ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
		ge:SetCode(EVENT_SPSUMMON_SUCCESS)
		ge:SetOperation(Glyphra.RecordLinkSummons)
		Duel.RegisterEffect(ge,0)
	end)
end
--Duel-wide progress belongs to the summoning player and survives zone changes,
--negation, recycling and turn changes. Revivals are not new Link Summons.
function Glyphra.RecordLinkSummons(e,tp,eg)
	for tc in eg:Iter() do
		if tc:IsSummonType(SUMMON_TYPE_LINK) then
			local code=tc:GetOriginalCode()
			for _,required in ipairs(Glyphra.PRECURSORS) do
				local p=tc:GetSummonPlayer()
				if code==required and Duel.GetFlagEffect(p,code)==0 then Duel.RegisterFlagEffect(p,code,0,0,1) end
			end
		end
	end
end
function Glyphra.HasFullLinkHistory(tp)
	for _,code in ipairs(Glyphra.PRECURSORS) do
		if Duel.GetFlagEffect(tp,code)==0 then return false end
	end
	return true
end

--Explicit card effects, not inherent rules of the Illusion monster Type.
--Canonical Illusion protection for this monster and its battle opponent.
function Glyphra.AddIllusionBattleEffects(c)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetTarget(function(e,tc)
		local handler=e:GetHandler()
		return tc==handler or tc==handler:GetBattleTarget()
	end)
	e1:SetValue(1)
	c:RegisterEffect(e1)
end

function Glyphra.CanSummonFragmentToken(tp)
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,Glyphra.TOKEN,Glyphra.SET,TYPES_TOKEN,0,0,1,RACE_ILLUSION,ATTRIBUTE_LIGHT)
end
function Glyphra.FragmentTokenTarget(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Glyphra.CanSummonFragmentToken(tp) end
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
--Protection is granted by the resolving creator, not inherent to the Token.
function Glyphra.SummonFragmentToken(e,tp,position)
	if not Glyphra.CanSummonFragmentToken(tp) then return end
	local token=Duel.CreateToken(tp,Glyphra.TOKEN)
	if not Duel.SpecialSummonStep(token,0,tp,tp,false,false,position or POS_FACEUP) then return end
	local protect=Effect.CreateEffect(e:GetHandler())
	protect:SetType(EFFECT_TYPE_SINGLE)
	protect:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	protect:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	protect:SetValue(1)
	protect:SetReset(RESET_EVENT|RESETS_STANDARD)
	token:RegisterEffect(protect,true)
	Duel.SpecialSummonComplete()
	return token
end

function Glyphra.AddSummonTrigger(c,id,category,target,operation,linkonly,property,index)
	index=index or 0
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,index))
	e:SetCategory(category)
	e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e:SetCode(linkonly and EVENT_SPSUMMON_SUCCESS or EVENT_SUMMON_SUCCESS)
	e:SetProperty(EFFECT_FLAG_DELAY|(property or 0))
	e:SetCountLimit(1,index==0 and id or {id,index})
	if linkonly then
		e:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) end)
	end
	e:SetTarget(target)
	e:SetOperation(operation)
	c:RegisterEffect(e)
	if not linkonly then
		local e2=e:Clone()
		e2:SetCode(EVENT_SPSUMMON_SUCCESS)
		c:RegisterEffect(e2)
	end
	return e
end
function Glyphra.AddHandSummon(c,id,description,index,condition)
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,description))
	e:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e:SetType(EFFECT_TYPE_IGNITION)
	e:SetRange(LOCATION_HAND)
	e:SetCountLimit(1,index==0 and id or {id,index})
	e:SetCondition(condition)
	e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
		if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
	end)
	e:SetOperation(function(e,tp)
		local tc=e:GetHandler()
		if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	end)
	c:RegisterEffect(e)
	return e
end
function Glyphra.AddMaterialPlacement(c,id)
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,1))
	e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e:SetCode(EVENT_TO_GRAVE)
	e:SetProperty(EFFECT_FLAG_DELAY)
	e:SetCountLimit(1,{id,1})
	e:SetCondition(function(e)
		local tc=e:GetHandler()
		return tc:IsPreviousLocation(LOCATION_MZONE) and tc:IsReason(REASON_LINK) and tc:IsReason(REASON_MATERIAL)
	end)
	e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
		if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Glyphra.CanPlace(e:GetHandler()) end
	end)
	e:SetOperation(function(e,tp)
		local tc=e:GetHandler()
		if tc:IsRelateToEffect(e) then Glyphra.PlaceAsSpell(tc,e,tp) end
	end)
	c:RegisterEffect(e)
	return e
end
function Glyphra.AddExtraZonePlacement(c,id)
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,1))
	e:SetType(EFFECT_TYPE_IGNITION)
	e:SetRange(LOCATION_MZONE)
	e:SetCountLimit(1,{id,1})
	e:SetCondition(function(e) return e:GetHandler():IsLocation(LOCATION_EMZONE) end)
	e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
		if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Glyphra.CanPlace(e:GetHandler()) end
	end)
	e:SetOperation(function(e,tp)
		local tc=e:GetHandler()
		if tc:IsRelateToEffect(e) and tc:IsControler(tp) and tc:IsFaceup() and tc:IsLocation(LOCATION_EMZONE) then
			Glyphra.PlaceAsSpell(tc,e,tp)
		end
	end)
	c:RegisterEffect(e)
	return e
end

function Glyphra.SpellToHand(c)
	return c:IsSetCard(Glyphra.SET) and c:IsSpell() and c:IsAbleToHand()
end
function Glyphra.SpellTrapToHand(c)
	return c:IsSetCard(Glyphra.SET) and c:IsSpellTrap() and c:IsAbleToHand()
end
function Glyphra.SearchTarget(filter)
	return function(e,tp,eg,ep,ev,re,r,rp,chk)
		if chk==0 then return Duel.IsExistingMatchingCard(filter,tp,LOCATION_DECK,0,1,nil) end
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	end
end
function Glyphra.SearchOperation(filter)
	return function(e,tp)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
function Glyphra.AddArrowPair(c,source,arrows,description)
	local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
	--Stored Links without permanent arrows gain only the temporary arrow pair.
	if c:IsLocation(LOCATION_SZONE) and not c:IsType(TYPE_LINK) then
		local link=Effect.CreateEffect(source)
		link:SetType(EFFECT_TYPE_SINGLE)
		link:SetCode(EFFECT_ADD_TYPE)
		link:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		link:SetValue(TYPE_LINK)
		link:SetReset(reset)
		c:RegisterEffect(link)
		local blank=link:Clone()
		blank:SetCode(EFFECT_CHANGE_LINKMARKER)
		blank:SetValue(0)
		c:RegisterEffect(blank)
	end
	local e=Effect.CreateEffect(source)
	e:SetType(EFFECT_TYPE_SINGLE)
	e:SetCode(EFFECT_ADD_LINKMARKER)
	for i,pair in ipairs(Glyphra.ARROW_PAIRS) do
		if arrows==pair then
			e:SetProperty(EFFECT_FLAG_CLIENT_HINT)
			e:SetDescription(aux.Stringid(951004019,4+i))
			break
		end
	end
	if description then
		e:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		e:SetDescription(description)
	end
	e:SetValue(arrows)
	e:SetReset(reset)
	c:RegisterEffect(e)
	return e
end
function Glyphra.SelectArrowPair(tp,id,offset)
	local index=Duel.SelectOption(tp,aux.Stringid(id,offset),aux.Stringid(id,offset+1),
		aux.Stringid(id,offset+2),aux.Stringid(id,offset+3))
	return Glyphra.ARROW_PAIRS[index+1]
end
function Glyphra.ExtraDeckLock(e,tp)
	local te=Effect.CreateEffect(e:GetHandler())
	te:SetType(EFFECT_TYPE_FIELD)
	te:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	te:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	te:SetTargetRange(1,0)
	te:SetTarget(function(e,c) return c:IsLocation(LOCATION_EXTRA) and not c:IsSetCard(Glyphra.SET) end)
	te:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(te,tp)
end
