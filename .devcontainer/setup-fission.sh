#!/bin/bash
set -e

FISSION_NAMESPACE="fission"

if ! minikube status &>/dev/null; then
    echo "Starting minikube..."
    minikube start
fi

echo "Waiting for minikube to be ready..."
for i in {1..30}; do
    if kubectl cluster-info &>/dev/null; then
        break
    fi
    echo "Waiting for minikube... ($i/30)"
    sleep 2
done

if ! kubectl cluster-info &>/dev/null; then
    echo "Minikube API server is not responding. Cluster appears to be in a broken state."
    echo "Attempting to delete and recreate..."
    minikube delete || true
    minikube start
    
    echo "Waiting for minikube to be ready after recreation..."
    for i in {1..30}; do
        if kubectl cluster-info &>/dev/null; then
            break
        fi
        echo "Waiting for minikube... ($i/30)"
        sleep 2
    done
fi

kubectl wait --for=condition=ready node --all --timeout=120s || true

if ! kubectl get namespace "$FISSION_NAMESPACE" &>/dev/null; then
    echo "Creating Fission namespace..."
    kubectl create namespace "$FISSION_NAMESPACE"
fi

if ! kubectl get crd functions.fission.io &>/dev/null; then
    echo "Applying Fission CRDs..."
    kubectl create -k "github.com/fission/fission/crds/v1?ref=v1.21.0" || true
fi

if ! helm list -n "$FISSION_NAMESPACE" | grep -q fission; then
    echo "Installing Fission via Helm..."
    helm install fission fission-charts/fission-all \
        --namespace "$FISSION_NAMESPACE" \
        --version v1.21.0 \
        --set serviceType=NodePort,routerServiceType=NodePort || true
else
    echo "Fission is already installed."
fi

echo "Fission setup complete!"

