<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:s="http://www.w3.org/2000/svg" xmlns:dyn="http://exslt.org/dynamic">
  <xsl:output method="xml" indent="yes"/>
  <xsl:strip-space elements="*"/>

  <xsl:template match="/">
    <xsl:apply-templates select="/s:svg"/>
  </xsl:template>  

  <xsl:template match="/s:svg">
    <svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" class="active">
      <xsl:attribute name="width"><xsl:value-of select="@width"/></xsl:attribute>
      <xsl:attribute name="height"><xsl:value-of select="@height"/></xsl:attribute>
      <xsl:attribute name="viewBox"><xsl:value-of select="@viewBox"/></xsl:attribute>
      <g>
        <xsl:attribute name="id"><xsl:value-of select="s:g/@id"/></xsl:attribute>
        <xsl:attribute name="graph"><xsl:value-of select="s:g/@graph"/></xsl:attribute>
        <xsl:attribute name="transform"><xsl:value-of select="s:g/@transform"/></xsl:attribute>
        <xsl:apply-templates select="/s:svg/s:g/s:g[@class='node']"/>
        <xsl:apply-templates select="/s:svg/s:g/s:g[@class='edge']"/>
      </g>
    </svg>
  </xsl:template>  

  <xsl:template match="/s:svg/s:g/s:g[@class='edge']">
    <xsl:copy>
      <xsl:attribute name="class">edge</xsl:attribute>
      <xsl:apply-templates select="@id|node()"/>
      <xsl:if test="starts-with(@id, 'edge_')"> 
        <xsl:call-template name="print-path">
          <xsl:with-param name="par"><xsl:value-of select="concat('/s:svg/s:g/s:g[@class=&quot;edge&quot; and @id=&quot;',@id,'_a&quot;]/s:path')"/></xsl:with-param>
        </xsl:call-template>
        <xsl:call-template name="print-path">
          <xsl:with-param name="par"><xsl:value-of select="concat('/s:svg/s:g/s:g[@class=&quot;edge&quot; and @id=&quot;',@id,'_b&quot;]/s:path')"/></xsl:with-param>
        </xsl:call-template>
      </xsl:if>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="/s:svg/s:g/s:g[@class='node']">
    <xsl:copy>
      <xsl:if test="starts-with(@id, 'entity_subject_')"> 
        <xsl:attribute name="class">entity subject</xsl:attribute>
        <xsl:attribute name="onmouseover">over_entity(this)</xsl:attribute>
        <xsl:attribute name="onmouseout">out_entity(this)</xsl:attribute>
      </xsl:if> 
      <xsl:if test="starts-with(@id, 'entity_role_')"> 
        <xsl:attribute name="class">entity role</xsl:attribute>
        <xsl:attribute name="onmouseover">over_entity(this)</xsl:attribute>
        <xsl:attribute name="onmouseout">out_entity(this)</xsl:attribute>
      </xsl:if> 
      <xsl:if test="starts-with(@id, 'entity_unit_')"> 
        <xsl:attribute name="class">entity unit</xsl:attribute>
        <xsl:attribute name="onmouseover">over_entity(this)</xsl:attribute>
        <xsl:attribute name="onmouseout">out_entity(this)</xsl:attribute>
      </xsl:if> 
      <xsl:apply-templates select="@id|node()"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template name="print-path">
    <xsl:param name="par"/>
    <s:path>
      <xsl:attribute name="d">
        <xsl:value-of select="dyn:evaluate(concat($par,'/@d'))"/>
      </xsl:attribute>
      <xsl:attribute name="fill">
        <xsl:value-of select="dyn:evaluate(concat($par,'/@fill'))"/>
      </xsl:attribute>
      <xsl:attribute name="stroke">
        <xsl:value-of select="dyn:evaluate(concat($par,'/@stroke'))"/>
      </xsl:attribute>
    </s:path>
  </xsl:template>

  <xsl:template match="@*|node()">
    <xsl:copy>
      <xsl:apply-templates select="@*|node()"/>
    </xsl:copy>
  </xsl:template>
  
</xsl:stylesheet>
