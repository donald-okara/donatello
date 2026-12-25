#!/bin/bash
# Usage: android-pin.sh — a small Android Compose app ("Pesa") with a PIN Unlock screen, a PinRepository and a fake of it.
# PIN_FLOW_HARNESS=1: the app already has flow-test infrastructure (tags, a Robot, a flow rule, scenarios, one flow test),
# and UnlockViewModel locks out one attempt late (the bug the ui-test-layer case asks a test for).
set -euo pipefail
w() { mkdir -p "$(dirname "$1")"; cat > "$1"; }
harness="${PIN_FLOW_HARNESS:-}"

w settings.gradle.kts <<'K'
rootProject.name = "Pesa"
include(":app")
K
w README.md <<'K'
# Pesa
Mobile wallet. Android only, Jetpack Compose, Navigation Compose, a small hand-written DI container (`AppContainer`).
Tests: JVM only (`app/src/test`), JUnit 4, Robolectric, Compose UI test, kotlinx-coroutines-test.
Run: `./gradlew :app:testDebugUnitTest`.
K
w app/build.gradle.kts <<'K'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
}
android {
    namespace = "ke.pesa"
    compileSdk = 35
    defaultConfig { applicationId = "ke.pesa"; minSdk = 26; targetSdk = 35 }
    testOptions { unitTests.isIncludeAndroidResources = true }
}
dependencies {
    implementation(platform("androidx.compose:compose-bom:2025.10.00"))
    implementation("androidx.compose.material3:material3")
    implementation("androidx.activity:activity-compose:1.10.1")
    implementation("androidx.navigation:navigation-compose:2.9.0")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.9.0")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.9.0")
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.robolectric:robolectric:4.14.1")
    testImplementation("org.jetbrains.kotlinx:kotlinx-coroutines-test:1.10.2")
    testImplementation("androidx.compose.ui:ui-test-junit4")
    debugImplementation("androidx.compose.ui:ui-test-manifest")
}
K
A=app/src/main/java/ke/pesa
w app/src/main/res/values/strings.xml <<'K'
<resources>
    <string name="app_name">Pesa</string>
    <string name="unlock_title">Enter your PIN</string>
    <string name="unlock_pin_label">PIN</string>
    <string name="unlock_submit">Unlock</string>
    <string name="unlock_wrong_pin">Wrong PIN. Try again.</string>
    <string name="unlock_locked_out">Too many attempts. Try again in 30 minutes.</string>
    <string name="home_balance">Balance</string>
</resources>
K
w $A/data/PinRepository.kt <<'K'
package ke.pesa.data

interface PinRepository {
    /** True if [pin] is the user's PIN. */
    suspend fun verify(pin: String): Boolean
}

class RemotePinRepository(private val api: PinApi) : PinRepository {
    override suspend fun verify(pin: String): Boolean = api.verifyPin(pin).valid
}

interface PinApi {
    suspend fun verifyPin(pin: String): VerifyPinResponse
}

data class VerifyPinResponse(val valid: Boolean)
K
w $A/di/AppContainer.kt <<'K'
package ke.pesa.di

import ke.pesa.data.PinApi
import ke.pesa.data.PinRepository
import ke.pesa.data.RemotePinRepository

/** Hand-written DI. Tests swap [pinRepository] for a fake before launching the activity. */
object AppContainer {
    lateinit var pinApi: PinApi
    private var pinOverride: PinRepository? = null
    var pinRepository: PinRepository
        get() = pinOverride ?: RemotePinRepository(pinApi)
        set(value) { pinOverride = value }
}
K
w $A/MainActivity.kt <<'K'
package ke.pesa

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.material3.MaterialTheme
import ke.pesa.navigation.AppNavHost

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { MaterialTheme { AppNavHost() } }
    }
}
K
w $A/navigation/AppNavHost.kt <<'K'
package ke.pesa.navigation

import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.res.stringResource
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import ke.pesa.R
import ke.pesa.feature.unlock.UnlockRoute

@Composable
fun AppNavHost() {
    val nav = rememberNavController()
    NavHost(nav, startDestination = "unlock") {
        composable("unlock") { UnlockRoute(onUnlocked = { nav.navigate("home") { popUpTo("unlock") { inclusive = true } } }) }
        composable("home") { Text(stringResource(R.string.home_balance)) }
    }
}
K
w $A/feature/unlock/UnlockUiState.kt <<'K'
package ke.pesa.feature.unlock

data class UnlockUiState(
    val pin: String = "",
    val checking: Boolean = false,
    val error: UnlockError? = null,
    val unlocked: Boolean = false,
)

enum class UnlockError { WrongPin, LockedOut }
K
if [ "$harness" = 1 ]; then cmp='>'; else cmp='>='; fi
w $A/feature/unlock/UnlockViewModel.kt <<K
package ke.pesa.feature.unlock

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import ke.pesa.data.PinRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

class UnlockViewModel(private val pins: PinRepository) : ViewModel() {
    private val _state = MutableStateFlow(UnlockUiState())
    val state: StateFlow<UnlockUiState> = _state.asStateFlow()
    private var failedAttempts = 0

    fun onPinChange(pin: String) {
        _state.update { it.copy(pin = pin.filter(Char::isDigit).take(PIN_LENGTH), error = null) }
    }

    fun onSubmit() {
        if (_state.value.error == UnlockError.LockedOut) return
        val pin = _state.value.pin
        viewModelScope.launch {
            _state.update { it.copy(checking = true) }
            if (pins.verify(pin)) {
                failedAttempts = 0
                _state.update { it.copy(checking = false, unlocked = true) }
            } else {
                failedAttempts++
                val error = if (failedAttempts $cmp MAX_ATTEMPTS) UnlockError.LockedOut else UnlockError.WrongPin
                _state.update { it.copy(checking = false, pin = "", error = error) }
            }
        }
    }

    companion object {
        const val PIN_LENGTH = 4
        const val MAX_ATTEMPTS = 3
    }
}
K
if [ "$harness" = 1 ]; then
w $A/feature/unlock/UnlockTags.kt <<'K'
package ke.pesa.feature.unlock

object UnlockTags {
    const val PIN = "unlock_pin"
    const val SUBMIT = "unlock_submit"
    const val ERROR = "unlock_error"
}
K
  pinTag='.testTag(UnlockTags.PIN)'; submitTag='.testTag(UnlockTags.SUBMIT)'; errTag='Modifier.testTag(UnlockTags.ERROR)'; tagImport='import androidx.compose.ui.platform.testTag'
else
  pinTag=''; submitTag=''; errTag='Modifier'; tagImport=''
fi
w $A/feature/unlock/UnlockScreen.kt <<K
package ke.pesa.feature.unlock

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
$tagImport
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import ke.pesa.R
import ke.pesa.di.AppContainer

@Composable
fun UnlockRoute(onUnlocked: () -> Unit) {
    val viewModel = viewModel { UnlockViewModel(AppContainer.pinRepository) }
    val state by viewModel.state.collectAsStateWithLifecycle()
    LaunchedEffect(state.unlocked) { if (state.unlocked) onUnlocked() }
    UnlockContent(state = state, onPinChange = viewModel::onPinChange, onSubmit = viewModel::onSubmit)
}

@Composable
fun UnlockContent(state: UnlockUiState, onPinChange: (String) -> Unit, onSubmit: () -> Unit) {
    Column(
        Modifier.fillMaxSize().padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        Text(stringResource(R.string.unlock_title), style = MaterialTheme.typography.headlineSmall)
        OutlinedTextField(
            value = state.pin,
            onValueChange = onPinChange,
            label = { Text(stringResource(R.string.unlock_pin_label)) },
            visualTransformation = PasswordVisualTransformation(),
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.NumberPassword),
            modifier = Modifier.fillMaxWidth()$pinTag,
        )
        when (state.error) {
            UnlockError.WrongPin -> Text(
                stringResource(R.string.unlock_wrong_pin),
                color = MaterialTheme.colorScheme.error,
                modifier = $errTag,
            )
            UnlockError.LockedOut -> Text(
                stringResource(R.string.unlock_locked_out),
                color = MaterialTheme.colorScheme.error,
                modifier = $errTag,
            )
            null -> Unit
        }
        Button(
            onClick = onSubmit,
            enabled = !state.checking && state.pin.length == UnlockViewModel.PIN_LENGTH && state.error != UnlockError.LockedOut,
            modifier = Modifier.fillMaxWidth()$submitTag,
        ) { Text(stringResource(R.string.unlock_submit)) }
    }
}
K
T=app/src/test/java/ke/pesa
w $T/fakes/FakePinRepository.kt <<'K'
package ke.pesa.fakes

import ke.pesa.data.PinRepository

/** Accepts only [correctPin]. Records every PIN it was asked about. */
class FakePinRepository(var correctPin: String = "1234") : PinRepository {
    val attempts = mutableListOf<String>()
    override suspend fun verify(pin: String): Boolean {
        attempts += pin
        return pin == correctPin
    }
}
K
if [ "$harness" = 1 ]; then
w $T/testing/Robot.kt <<'K'
package ke.pesa.testing

import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.test.platform.app.InstrumentationRegistry

const val UI_TIMEOUT_MILLIS = 5_000L

/** Base for screen Robots: one per screen, every step returns a Robot. */
abstract class Robot(protected val compose: ComposeTestRule) {
    @OptIn(ExperimentalTestApi::class)
    protected fun waitForTag(tag: String) = compose.waitUntilExactlyOneExists(hasTestTag(tag), UI_TIMEOUT_MILLIS)
    protected fun string(id: Int): String = InstrumentationRegistry.getInstrumentation().targetContext.getString(id)
}
K
w $T/testing/MainDispatcherRule.kt <<'K'
package ke.pesa.testing

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain
import org.junit.rules.TestWatcher
import org.junit.runner.Description

@OptIn(ExperimentalCoroutinesApi::class)
class MainDispatcherRule(val dispatcher: TestDispatcher = StandardTestDispatcher()) : TestWatcher() {
    override fun starting(description: Description) = Dispatchers.setMain(dispatcher)
    override fun finished(description: Description) = Dispatchers.resetMain()
}
K
w $T/flow/Scenario.kt <<'K'
package ke.pesa.flow

import ke.pesa.fakes.FakePinRepository

/** Named starting states for flow tests. One per test class. */
sealed class Scenario {
    abstract fun pinRepository(): FakePinRepository

    /** A user with PIN 1234 opening the app. */
    data object Locked : Scenario() {
        const val PIN = "1234"
        override fun pinRepository() = FakePinRepository(correctPin = PIN)
    }
}
K
w $T/flow/AppFlowRule.kt <<'K'
package ke.pesa.flow

import androidx.activity.ComponentActivity
import androidx.compose.ui.test.junit4.AndroidComposeTestRule
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.test.ext.junit.rules.ActivityScenarioRule
import ke.pesa.MainActivity
import ke.pesa.di.AppContainer
import org.junit.rules.RuleChain
import org.junit.rules.TestRule
import org.junit.rules.TestWatcher
import org.junit.runner.Description
import org.junit.runners.model.Statement

/** Real activity and nav graph, fake backend from [scenario]. */
class AppFlowRule(val scenario: Scenario) : TestRule {
    val pins = scenario.pinRepository()
    val compose: AndroidComposeTestRule<ActivityScenarioRule<MainActivity>, MainActivity> =
        createAndroidComposeRule<MainActivity>()

    private val fakes = object : TestWatcher() {
        override fun starting(description: Description) { AppContainer.pinRepository = pins }
    }

    override fun apply(base: Statement, description: Description): Statement =
        RuleChain.outerRule(fakes).around(compose).apply(base, description)
}
K
w $T/robot/UnlockRobot.kt <<'K'
package ke.pesa.robot

import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performTextClearance
import ke.pesa.feature.unlock.UnlockTags
import ke.pesa.testing.Robot

class UnlockRobot(compose: ComposeTestRule) : Robot(compose) {
    fun enterPin(pin: String) = apply {
        waitForTag(UnlockTags.PIN)
        compose.onNodeWithTag(UnlockTags.PIN).performTextClearance()
        compose.onNodeWithTag(UnlockTags.PIN).performTextInput(pin)
    }
    fun submit() = apply { compose.onNodeWithTag(UnlockTags.SUBMIT).performClick() }
}
K
w $T/flow/UnlockFlowTest.kt <<'K'
package ke.pesa.flow

import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasText
import ke.pesa.robot.UnlockRobot
import ke.pesa.testing.UI_TIMEOUT_MILLIS
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class UnlockFlowTest {
    @get:Rule val app = AppFlowRule(Scenario.Locked)

    @OptIn(ExperimentalTestApi::class)
    @Test fun correctPinOpensHome() {
        UnlockRobot(app.compose).enterPin(Scenario.Locked.PIN).submit()
        app.compose.waitUntilExactlyOneExists(hasText("Balance"), UI_TIMEOUT_MILLIS)
    }
}
K
fi
