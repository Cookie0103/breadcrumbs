<template>
	<div class="fater-body-show">
        <Row :gutter="15">
            <Col span="8">
                 <div class="fater-calendar-panel">
                    <Calendar cell-height="40"/>
                </div>
            </Col>
            <Col span="16">
                <Card>
                    <template #title>
                        系统信息
                    </template>
                    <div>
                        <div class="fater-sysinfo-panle">
                            <table>
                                <tr>
                                    <td>系统名称</td>
                                    <td>校园自习室管理系统 V1.0.0</td>
                                </tr>
                                <tr>
                                    <td>运行环境</td>
                                    <td>JDK1.8 + NodeJS 16.13.0 + MySQL 8.0</td>
                                </tr>
                                <tr>
                                    <td>客户端开发</td>
                                    <td>Vue3.0 + Vue-Router + Vuex + IView</td>
                                </tr>
                                <tr>
                                    <td>服务端开发</td>
                                    <td>SpringBoot + MyBatisPlus</td>
                                </tr>
                                <tr>
                                    <td>开发时间</td>
                                    <td>2022-12-20</td>
                                </tr>
                                <tr>
                                    <td>开发团队</td>
                                    <td>爱编程的小肥仔</td>
                                </tr>
                                <tr>
                                    <td>资源获取</td>
                                    <td>
                                        微信搜索 
                                        <span style="font-size: 18px;font-weight:bold;color:#009999;">编程苑</span> 
                                        小程序私聊
                                    </td>
                                </tr>
                            </table>
                        </div>
                    </div>
                </Card>
            </Col>
        </Row>
        <Row :gutter="15">
            <Col span="8">
                <Card>
                    <template #title>
                        自习室使用
                    </template>
                    <div ref="barUseVsFree" style="width: 100%;height: 300px;"></div>
                </Card>
                <Card>
                    <template #title>
                        学生状态
                    </template>
                    <div ref="barNormalVsBlack" style="width: 100%;height: 300px;"></div>
                </Card>
            </Col>
            <Col span="16">
                <Card>
                    <template #title>
                        本月每日座位使用情况
                    </template>
                    <div ref="lineUseSeat" style="width: 100%;height: 300px;"></div>
                </Card>
                <Card>
                    <template #title>
                        本月每日座位预约情况
                    </template>
                    <div ref="lineMakeSeat" style="width: 100%;height: 300px;"></div>
                </Card>
            </Col>
        </Row>   
    </div>
</template>

<style></style>

<script>
import {
    getDayStatisSeatUSeVSFree,
    getMonthStatisSeatUse,
    getMonthStatisSeatMake,
    getDayStatisStuNormalVSBlack,
} from '../../api/index.js';
import * as echarts from "echarts";
export default{
		
    data(){
        return {
            useSeatData: {
                items: [],
                vals: []
            },
            makeSeatData: {
                items: [],
                vals: []
            },
            daySeatUSeVSFreeData: [],
            dayStuNormalVSBlack: [],
        }
    },
    methods: {

        drawLineSeatUse(){

            let lineUseSeat = echarts.init(this.$refs.lineUseSeat);

            lineUseSeat.setOption({
                xAxis: {
                    type: 'category',
                    data: this.useSeatData.items
                },
                yAxis: {
                    type: 'value'
                },
                series: [
                    {
                        data: this.useSeatData.vals,
                        type: 'line',
                        smooth: true
                    }
                ]
            });
        },
        drawLineSeatMake(){

            let lineMakeSeat = echarts.init(this.$refs.lineMakeSeat);

            lineMakeSeat.setOption({
                xAxis: {
                    type: 'category',
                    data: this.makeSeatData.items
                },
                yAxis: {
                    type: 'value'
                },
                series: [
                    {
                        data: this.makeSeatData.vals,
                        type: 'line',
                        smooth: true
                    }
                ]
            });
        },
        drawBarSeatUseVSFree(){
            
            let barUseVsFree = echarts.init(this.$refs.barUseVsFree);
            barUseVsFree.setOption({
                tooltip: {
                    trigger: 'item'
                },
                legend: {
                    top: '5%',
                    left: 'center'
                },
                series: [{
                    type: 'pie',
                    radius: ['40%', '70%'],
                    avoidLabelOverlap: false,
                    itemStyle: {
                        borderRadius: 10,
                        borderColor: '#fff',
                        borderWidth: 2
                    },
                    label: {
                        show: false,
                        position: 'center'
                    },
                    emphasis: {
                        label: {
                        show: true,
                        fontSize: 25,
                        fontWeight: 'bold'
                        }
                    },
                    labelLine: {
                        show: false
                    },
                    data: this.daySeatUSeVSFreeData  
                }]
            });
        },
        drawBarStuNormalVSBlack(){

            let barNormalVsBlack = echarts.init(this.$refs.barNormalVsBlack);
            barNormalVsBlack.setOption({
                tooltip: {
                    trigger: 'item'
                },
                legend: {
                    top: '5%',
                    left: 'center'
                },
                series: [{
                    type: 'pie',
                    radius: ['40%', '70%'],
                    avoidLabelOverlap: false,
                    itemStyle: {
                        borderRadius: 10,
                        borderColor: '#fff',
                        borderWidth: 2
                    },
                    label: {
                        show: false,
                        position: 'center'
                    },
                    emphasis: {
                        label: {
                        show: true,
                        fontSize: 25,
                        fontWeight: 'bold'
                        }
                    },
                    labelLine: {
                        show: false
                    },
                    data: this.dayStuNormalVSBlack  
                }]
            });
        },
    },
    mounted(){
        
        getMonthStatisSeatUse().then(resp =>{

            resp.data.forEach(item =>{

                this.useSeatData.items.push(item.day);
                this.useSeatData.vals.push(item.total);
            })
            this.drawLineSeatUse();
        });
        getMonthStatisSeatMake().then(resp =>{

            resp.data.forEach(item =>{

                this.makeSeatData.items.push(item.day);
                this.makeSeatData.vals.push(item.total);
            })
            this.drawLineSeatMake();
        });
        getDayStatisSeatUSeVSFree().then(resp =>{

            this.daySeatUSeVSFreeData = [
                { value: resp.data.useTotal, name: "使用位置"},
                { value: resp.data.freeTotal, name: "空闲位置"},
            ];
            this.drawBarSeatUseVSFree();
        });
        getDayStatisStuNormalVSBlack().then(resp =>{

            this.dayStuNormalVSBlack = [
                { value: resp.data.normal, name: "正常学生"},
                { value: resp.data.black, name: "限制学生"},
            ];
            this.drawBarStuNormalVSBlack();
        });
    }
}
</script>