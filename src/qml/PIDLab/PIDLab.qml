import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import QtCharts

import FlightLaboratory as FL

import "../BasicComponents/" as BC

Item {
    id: root

    property var padding: 5

    clip: true

    function applyPidParams(pValue, iValue, dValue) {
        pidLabAdapter.setControllerParams({
            kp: pValue,
            ki: iValue,
            kd: dValue
        })
    }

    function applySetpointChange(value) {
        pidLabAdapter.configureScenario({ magnitude: value })
    }

    function applyPitchModelParams(pitchDamping, elevatorEffectiveness) {
        pidLabAdapter.setModelParams({
            pitch_damping: pitchDamping,
            elevator_effectiveness: elevatorEffectiveness
        })
    }

    function restartEngine() {
        pidLabAdapter.restartEngine()
        timeTracker.simTime = 0.0
        actualSeries.clear()
        targetSeries.clear()
        xAxis.min = 0.0
        xAxis.max = 10.0
    }

    function rerunSimulation() {
        applyPidParams(controlLoopDisplay.kp, controlLoopDisplay.ki, controlLoopDisplay.kd)
        applySetpointChange(controlLoopDisplay.setpointMagnitude)
        applyPitchModelParams(
            controlLoopDisplay.pitchDamping,
            controlLoopDisplay.elevatorEffectiveness
        )
        restartEngine()
    }

    FL.PidLabAdapter {
        id: pidLabAdapter
        controlLoopType: "pid"
        dt: 0.01

        // Create response/time datapoint to append to time series
        onResponseChanged: {
            timeTracker.simTime += pidLabAdapter.dt
            actualSeries.append(timeTracker.simTime, pidLabAdapter.response)
            
            // Keep dynamic rolling window
            if (timeTracker.simTime > xAxis.max) {
                xAxis.min = timeTracker.simTime - 10.0
                xAxis.max = timeTracker.simTime
            }
        }

        onSetpointChanged: {
            targetSeries.append(timeTracker.simTime, pidLabAdapter.setpoint)
            
            // Keep dynamic rolling window
            if (timeTracker.simTime > xAxis.max) {
                xAxis.min = timeTracker.simTime - 10.0
                xAxis.max = timeTracker.simTime
            }
        }
    }

    Connections {
        target: pidLabAdapter

        function onControllerConfigurationError(error) {
            console.error(error)
        }

        function onModelConfigurationError(error) {
            console.error(error)
        }
    }

    QtObject {
        id: timeTracker
        property real simTime: 0.0
    }
    
    RowLayout {

        anchors.fill: parent
        anchors.margins: parent.width / 100
        spacing: parent.width / 100

        ColumnLayout {
            Layout.preferredWidth: root.width / 2
            Layout.fillHeight: true
            spacing: parent.height / 50
            
            ArtificialHorizion {
                id: artificialHorizion
                visible: true
                pitch: pidLabAdapter.response
                roll: 0
                attitudeValid: pidLabAdapter.attitudeValid
                
                // Layout.margins: -root.width / 50
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            PIDControlLoopDisplay {
                id: controlLoopDisplay
                Layout.fillWidth: true
                Layout.fillHeight: true
                Component.onCompleted: root.applyPidParams(kp, ki, kd)
                onApplyRequested: root.rerunSimulation()
                onTuningGuideRequested: tuningGuide.open()
            }
        }

        ColumnLayout {

            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth:  root.width / 2
            Layout.minimumWidth: 0
            spacing: parent.height / 50

            Item {
                id: controlChart
                Layout.fillWidth: true
                Layout.preferredHeight: root.height / 2
                Layout.fillHeight: true
                Layout.minimumWidth: 0
                Layout.minimumHeight: 0

                ChartView {
                    id: chart

                    anchors.fill: parent

                    theme: ChartView.ChartThemeDark 
                    antialiasing: true
                    animationOptions: ChartView.NoAnimation
                    
                    ValueAxis {
                        id: xAxis
                        titleText: "Simulation Time (s)"
                        min: 0.0
                        max: 10.0
                        tickCount: 6
                        labelFormat: "%.1f"
                    }

                    ValueAxis {
                        id: yAxis
                        titleText: "Pitch Angle"
                        min: -90
                        max: 90
                        tickCount: 5
                    }

                    LineSeries {
                        id: targetSeries
                        name: "Pitch Setpoint"
                        axisX: xAxis
                        axisY: yAxis
                        color: "#FF5722"
                        width: 2
                    }

                    LineSeries {
                        id: actualSeries
                        name: "Pitch Actual"
                        axisX: xAxis
                        axisY: yAxis
                        color: "#4CAF50"
                        width: 3
                    }
                }
            }

            RowLayout {
                id: telemetryRow

                readonly property real minimumCardWidth: 100

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: root.height / 2
                Layout.minimumWidth: 0
                Layout.minimumHeight: 0

                BC.TitledFrame {
                    id: telemetryFrame

                    title: "Telemetry"
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    visible: telemetryRow.width >= telemetryGrid.columns * telemetryRow.minimumCardWidth
                             + telemetryFrame.leftPadding + telemetryFrame.rightPadding

                    clip: true

                    GridLayout {
                        id: telemetryGrid
                        anchors.fill: parent
                        columns: 2

                        property real uniformTelemetryHeight: Math.max(
                            pitchTelemetry.implicitHeight,
                            overshootTelemetry.implicitHeight,
                            settlingTimeTelemetry.implicitHeight,
                            steadyStateErrorTelemetry.implicitHeight,
                            controlEffortTelemetry.implicitHeight,
                            accumulatedControlEffortTelemetry.implicitHeight
                        )

                        BC.TelemetryDisplay {
                            id: pitchTelemetry
                            title: "Pitch"
                            value: pidLabAdapter.response
                            unit: "°"
                            decimals: 1
                            Layout.preferredHeight: telemetryGrid.uniformTelemetryHeight
                        }

                        BC.TelemetryDisplay {
                            id: overshootTelemetry
                            title: "Overshoot"
                            value: pidLabAdapter.overshoot
                            unit: "°"
                            decimals: 1
                            Layout.preferredHeight: telemetryGrid.uniformTelemetryHeight
                        }

                        BC.TelemetryDisplay {
                            id: settlingTimeTelemetry
                            title: "Settling Time"
                            value: pidLabAdapter.settlingTime
                            unit: "s"
                            decimals: 2
                            Layout.preferredHeight: telemetryGrid.uniformTelemetryHeight
                        }

                        BC.TelemetryDisplay {
                            id: steadyStateErrorTelemetry
                            title: "Steady State Error"
                            value: pidLabAdapter.steadyStateError
                            unit: "°"
                            decimals: 2
                            Layout.preferredHeight: telemetryGrid.uniformTelemetryHeight
                        }

                        BC.TelemetryDisplay {
                            id: controlEffortTelemetry
                            title: "Control Effort"
                            value: pidLabAdapter.controlEffort
                            unit: ""
                            decimals: 2
                            Layout.preferredHeight: telemetryGrid.uniformTelemetryHeight
                        }

                        BC.TelemetryDisplay {
                            id: accumulatedControlEffortTelemetry
                            title: "Accumulated Control Effort"
                            value: pidLabAdapter.accumulatedControlEffort
                            unit: "·s"
                            decimals: 2
                            Layout.preferredHeight: telemetryGrid.uniformTelemetryHeight
                        }
                    }
                }
            }
        }
    }

    PIDTuningGuide {
        id: tuningGuide
    }
}
