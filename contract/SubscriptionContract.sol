// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";

// Contrato SubscriptionContract
contract SubscriptionContract is Ownable {
    using SafeMath for uint256;

    // Estructura para una suscripción
    struct Subscription {
        uint256 subscriptionId;
        address subscriber;
        uint256 amount; // Monto de la suscripción
        uint256 renewalDate; // Fecha de renovación
        uint256 planDuration; // Duración del plan (en días)
        bool active; // Estado de la suscripción
    }

    // Mapeo de suscripciones (por ID de suscripción)
    mapping(uint256 => Subscription) public subscriptions;

    // Contador de suscripciones
    uint256 private subscriptionCounter;

    // Eventos
    event SubscriptionCreated(uint256 subscriptionId, address indexed subscriber, uint256 amount, uint256 renewalDate);
    event SubscriptionRenewed(uint256 subscriptionId, uint256 newRenewalDate);
    event SubscriptionCancelled(uint256 subscriptionId);
    event SubscriptionUpgraded(uint256 subscriptionId, uint256 newPlanDuration);

    // Constructor
    constructor() {
        subscriptionCounter = 0; // Inicializa el contador de suscripciones
    }

    // Función para crear una nueva suscripción
    function createSubscription(uint256 amount, uint256 planDurationInDays) external payable returns (uint256) {
        require(msg.value == amount, "Insufficient payment");

        subscriptionCounter = subscriptionCounter.add(1);
        uint256 subscriptionId = subscriptionCounter;

        uint256 renewalDate = block.timestamp.add(planDurationInDays * 1 days);

        subscriptions[subscriptionId] = Subscription({
            subscriptionId: subscriptionId,
            subscriber: msg.sender,
            amount: amount,
            renewalDate: renewalDate,
            planDuration: planDurationInDays,
            active: true
        });

        emit SubscriptionCreated(subscriptionId, msg.sender, amount, renewalDate);

        return subscriptionId;
    }

    // Función para renovar una suscripción
    function renewSubscription(uint256 subscriptionId, uint256 additionalDurationInDays) external payable {
        Subscription storage subscription = subscriptions[subscriptionId];
        require(subscription.active, "Subscription is not active");
        require(subscription.subscriber == msg.sender, "Only the subscriber can renew the subscription");
        require(msg.value == subscription.amount, "Insufficient payment");

        uint256 newRenewalDate = subscription.renewalDate.add(additionalDurationInDays * 1 days);
        subscription.renewalDate = newRenewalDate;

        emit SubscriptionRenewed(subscriptionId, newRenewalDate);
    }

    // Función para cancelar una suscripción
    function cancelSubscription(uint256 subscriptionId) external {
        Subscription storage subscription = subscriptions[subscriptionId];
        require(subscription.active, "Subscription is not active");
        require(subscription.subscriber == msg.sender, "Only the subscriber can cancel the subscription");

        subscription.active = false;

        emit SubscriptionCancelled(subscriptionId);
    }

    // Función para actualizar el plan de una suscripción
    function upgradeSubscription(uint256 subscriptionId, uint256 newAmount, uint256 newPlanDurationInDays) external payable {
        Subscription storage subscription = subscriptions[subscriptionId];
        require(subscription.active, "Subscription is not active");
        require(subscription.subscriber == msg.sender, "Only the subscriber can upgrade the subscription");
        require(msg.value == newAmount, "Insufficient payment for the new plan");

        uint256 newRenewalDate = block.timestamp.add(newPlanDurationInDays * 1 days);
        subscription.amount = newAmount;
        subscription.planDuration = newPlanDurationInDays;
        subscription.renewalDate = newRenewalDate;

        emit SubscriptionUpgraded(subscriptionId, newPlanDurationInDays);
    }

    // Función para verificar si una suscripción es válida
    function isSubscriptionValid(uint256 subscriptionId) external view returns (bool) {
        Subscription memory subscription = subscriptions[subscriptionId];
        return subscription.active && block.timestamp < subscription.renewalDate;
    }

    // Función para obtener la información de una suscripción
    function getSubscriptionInfo(uint256 subscriptionId) external view returns (Subscription memory) {
        return subscriptions[subscriptionId];
    }

    // Función para retirar fondos del contrato (sólo el dueño)
    function withdrawFunds() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }
}
